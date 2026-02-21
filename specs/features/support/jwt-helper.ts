import jwt from 'jsonwebtoken';
import { JwtHelper } from './world';
import { config } from './config';

export class JwtHelperImpl implements JwtHelper {
  private readonly secret: string;
  private readonly expiresIn: number;

  constructor() {
    this.secret = config.auth.jwtSecret;
    this.expiresIn = config.auth.tokenExpiry;
  }

  generateToken(userId: string, role: string): string {
    return jwt.sign(
      { sub: userId, role },
      this.secret,
      { expiresIn: this.expiresIn },
    );
  }
}
