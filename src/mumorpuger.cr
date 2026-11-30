require "garnet-platform-glfw"
require "garnet-graphics-stb"
require "garnet-engine"

include Garnet
include Garnet::OpenGL
include Garnet::OpenGL::Systems
include Garnet::Scene::Components
include Garnet::Graphics::Components

class Card < Entity
  def initialize(x : Float32 = 0, y : Float32 = 0)
    # self << Camera.new
    source = Garnet::Content::FileSource.new(File.expand_path("../assets/card.png", __DIR__))
    asset = Garnet::Graphics::Texture.load(source, Garnet::Graphics::STBDecoder.new)
    texture = Sprite.new(Garnet::Graphics::TextureRegion.new(asset), anchor_x: 0.5_f32, anchor_y: 0.5_f32)
    self << texture
    self << Z.new(-10.0_f32)
    self << Transform.new(x: x, y: y)

    self << Garnet::Systems::Lambda.new do |e, dt|
      if t = self[Transform]?
        self << Transform.new(
          x: t.x,
          y: t.y,
          angle: t.angle + dt
        )
      end
    end
  end
end

Garnet::Platform::GLFWHost.open(1280, 800, "Garnet cards") do |host|
  renderer = Garnet::OpenGL::Renderer.new
  begin
    world = Entity.new
    world << Render.new(host, renderer)
    world << Card.new
    Loop.new(world, host).run(ENV["GARNET_EXAMPLE_FRAMES"]?.try(&.to_i))
  ensure
    renderer.close
  end
end
