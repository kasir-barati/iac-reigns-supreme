import { Injectable } from "@nestjs/common";
import { User } from "./user.dto";

const DUMMY_USERS: User[] = [
  { id: "u-1",  name: "Ada Lovelace",    email: "ada@example.com",    jobTitle: "Analyst" },
  { id: "u-2",  name: "Alan Turing",     email: "alan@example.com",   jobTitle: "Cryptographer" },
  { id: "u-3",  name: "Grace Hopper",    email: "grace@example.com",  jobTitle: "Rear Admiral" },
  { id: "u-4",  name: "Edsger Dijkstra", email: "edsger@example.com", jobTitle: "Professor" },
  { id: "u-5",  name: "Linus Torvalds",  email: "linus@example.com",  jobTitle: "Maintainer" },
  { id: "u-6",  name: "Margaret Hamilton", email: "margaret@example.com", jobTitle: "SW Engineer" },
  { id: "u-7",  name: "Ken Thompson",    email: "ken@example.com",    jobTitle: "Researcher" },
  { id: "u-8",  name: "Barbara Liskov",  email: "barbara@example.com", jobTitle: "Professor" },
  { id: "u-9",  name: "Rob Pike",        email: "rob@example.com",    jobTitle: "Engineer" },
  { id: "u-10", name: "Anita Borg",      email: "anita@example.com",  jobTitle: "Founder" },
];

@Injectable()
export class UsersService {
  list(): User[] {
    return DUMMY_USERS;
  }

  // The task says "do NOT care about ID, just return something with the same
  // ID you were given." We look the ID up in the dummy list; if it's not in
  // the list we invent a user with that ID.
  get(id: string): User {
    const match = DUMMY_USERS.find((u) => u.id === id);
    if (match) return match;
    return {
      id,
      name: `User ${id}`,
      email: `${id}@example.com`,
      jobTitle: "Placeholder",
    };
  }
}
