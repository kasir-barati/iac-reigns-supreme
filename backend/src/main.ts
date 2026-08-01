import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { DocumentBuilder, SwaggerModule } from "@nestjs/swagger";
import { AppModule } from "./app.module";

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Allow the React frontend to call the API from another origin.
  app.enableCors({ origin: true });

  const config = new DocumentBuilder()
    .setTitle("Users API")
    .setDescription("Dummy users endpoint for the fullstack demo.")
    .setVersion("1.0.0")
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup("api/docs", app, document);

  const port = Number(process.env.PORT ?? 3000);
  await app.listen(port, "0.0.0.0");
  console.log(`[backend] http://0.0.0.0:${port}/api/docs`);
}

bootstrap();
