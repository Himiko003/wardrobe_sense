import { Controller, Get, Param } from '@nestjs/common';
import { RegionsService } from './regions.service.js';

@Controller('regions')
export class RegionsController {
  constructor(private readonly regionsService: RegionsService) {}

  @Get('provinces')
  getProvinces() {
    return this.regionsService.getProvinces();
  }

  @Get('regencies/:provinceId')
  getRegencies(@Param('provinceId') provinceId: string) {
    return this.regionsService.getRegencies(provinceId);
  }

  @Get('districts/:regencyId')
  getDistricts(@Param('regencyId') regencyId: string) {
    return this.regionsService.getDistricts(regencyId);
  }

  @Get('villages/:districtId')
  getVillages(@Param('districtId') districtId: string) {
    return this.regionsService.getVillages(districtId);
  }
}
