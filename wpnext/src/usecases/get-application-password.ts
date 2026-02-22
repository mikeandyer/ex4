import type {
  GetApplicationPasswordService,
  GetApplicationPasswordCommand,
  GetApplicationPasswordResult,
} from '../services/application-passwords';

export interface GetApplicationPasswordDeps {
  getApplicationPasswordService: GetApplicationPasswordService;
}

export class GetApplicationPasswordUseCase {
  constructor(private readonly deps: GetApplicationPasswordDeps) {}

  async execute(
    command: GetApplicationPasswordCommand,
  ): Promise<GetApplicationPasswordResult> {
    return this.deps.getApplicationPasswordService.execute(command);
  }
}
