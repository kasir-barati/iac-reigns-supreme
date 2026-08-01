import { ApiProperty } from "@nestjs/swagger";

export class User {
  @ApiProperty({ example: "u-1" })
  id!: string;

  @ApiProperty({ example: "Ada Lovelace" })
  name!: string;

  @ApiProperty({ example: "ada@example.com" })
  email!: string;

  @ApiProperty({ example: "Analyst" })
  jobTitle!: string;
}
