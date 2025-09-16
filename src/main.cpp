#include <SFML/Graphics.hpp>
#include <SFML/Graphics/Image.hpp>
#include <SFML/System/Vector2.hpp>

int main() {
  sf::RenderWindow window =
      sf::RenderWindow(sf::VideoMode({640u, 480u}), "Cmake SFML Project");

  if (!sf::Shader::isAvailable()) {
    window.close();
    printf("Shaders not available for use!");
  }

  sf::Image image(sf::Vector2u(640, 480), sf::Color::White);
  sf::Texture tex;
  tex.loadFromImage(image);
  sf::Sprite sprite(tex);

  sf::Shader shader;
  if (!shader.loadFromFile("src/shaders/frag.glsl",
                           sf::Shader::Type::Fragment)) {
    printf("Opps didn't load the shader");
    window.close();
  }

  shader.setUniform("resolution", sf::Vector2f(680.0 / 2, 480.0 / 2));

  sf::Clock clk;
  clk.restart();

  while (window.isOpen()) {
    while (const std::optional event = window.pollEvent()) {
      if (event->is<sf::Event::Closed>()) {
        window.close();
      }
    }

    shader.setUniform("time", clk.getElapsedTime().asSeconds());

    sf::Vector2i mouse_pos = sf::Mouse::getPosition(window);
    shader.setUniform("mouse",
                      sf::Vector2f(mouse_pos.x, mouse_pos.y - 480.0 / 2));
    window.clear();

    window.draw(sprite, &shader);

    window.display();
  }

  return 0;
}
