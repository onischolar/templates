#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let lead=aa.at(0,default:(:))
  let creators=aa.slice(calc.min(1,aa.len()))
  let nm(a)=a.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(x=>x.name).dedup().join("；")
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let pv(k)=if blind{""}else{val(k)}
  let slot(k)=slots.at(k,default:[])
  let split(k,private:false)=(if private{pv(k)}else{val(k)}).split("｜")
  let lines(k,private:false)=(if private{pv(k)}else{val(k)}).split("；").map(x=>x.split("｜"))
  let tx(c,n:12pt,f:zh-serif,b:false)=text(c,lang:"zh",font:f,size:n,top-edge:n,bottom-edge:0pt,weight:if b{"bold"}else{"regular"})
  let rule(v)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),tx(if v==""{[ ]}else{v},n:16pt,f:zh-kai))
  let cover(k,v)=pad(left:44pt,right:36pt,grid(columns:(118pt,1fr),align:left+horizon,tx(k,n:16pt,f:zh-kai),rule(v)))
  let check(on)=box(width:8pt,height:8pt,stroke:.55pt,if on{place(top+left,polygon((1pt,4pt),(2pt,3.5pt),(3.5pt,5.5pt),(7pt,1pt),(7.6pt,1.5pt),(3.7pt,7pt),fill:black))})
  let title(c)=block(sticky:true,above:0pt,below:14pt,inset:(top:6.5pt),tx(c,n:16pt,f:zh-sans,b:true))
  let box-text(content,min:55pt)=block(width:100%,breakable:true,inset:(x:9pt,y:8pt),stroke:.6pt,{
    context{let h=measure(block(width:489pt,content)).height;content;if h < min{v(min - h)}}
  })
  let rows(values,cols,n)=range(calc.max(n,values.len())).map(i=>{
    let r=values.at(i,default:())
    range(cols).map(j=>r.at(j,default:""))
  }).flatten()
  let numbered(values,cols,n)=range(calc.max(n,values.len())).map(i=>{
    let r=values.at(i,default:())
    (str(i+1),..range(cols).map(j=>r.at(j,default:"")))
  }).flatten()
  let cert=split("organization_register",private:true)
  let stats=split("organization_stats",private:true)
  let representatives=split("organization_representative",private:true)
  let project=split("stage_metrics")
  let contact-a=split("contact_info",private:true)
  let contact-b=split("finance_contact_info",private:true)
  let lead-data=split("lead_info",private:true)
  let staff-data=lines("creator_details",private:true)
  let chosen=val("project_kind")
  let kinds=(new:"大型舞台剧和作品新创项目",large:"大型舞台经典剧目整理复排项目",improve:"中小型剧（节）目和作品修改提高项目",small:"中小型剧（节）目和作品整理复排项目")
  let kind=kinds.at(chosen,default:kinds.new)
  let major=("戏曲","话剧","歌剧","舞剧","音乐剧（歌舞剧）","儿童剧","杂技剧","木偶剧","皮影戏","小剧场戏剧","交响乐","民族管弦乐","曲艺（长篇、中篇）","具有创新性、跨界融合特点的表演艺术形式")
  let minor=("戏曲小戏","独幕剧","小话剧","小歌剧","小舞剧","单乐章管弦乐","独奏曲","重奏曲","室内乐","民乐小合奏","歌曲","合唱","单人舞","双人舞","三人舞","群舞","曲艺（短篇）","小品","木偶小剧","皮影小戏","杂技","魔术","滑稽","具有创新性、跨界融合特点的表演艺术形式")
  let themes=("社会主义核心价值观","爱国主义","优秀传统文化","弘扬革命文化","改革开放","乡村振兴","全面建设小康社会","讲好云南故事","讴歌党、讴歌祖国、讴歌人民、讴歌英雄","民族团结进步示范区","一带一路","生态文明建设","文化和旅游融合发展","文化惠民","戏曲濒危剧种传承发展","廉洁文化","法治建设","重大历史","重大革命","重大现实","民族宗教","少数民族")
  let subjects=("历史","现实","都市","工业","农村","军旅","青少年","神话","传奇","科幻","其他")
  let marked(items,value)={
    set text(size:10.5pt,top-edge:10.5pt)
    for a in items{[#a #check(a in value)　]}
  }
  let chosen-arts=(val("art_kind"),)
  let schedule=split("timeline")
  let budgets=lines("budget_rows")
  let org=if pv("organization")!=""{pv("organization")}else{unit(lead)}
  set document(title:meta.title,author:aa.map(nm))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true,above:9pt,below:9pt)
  show figure:set block(above:22pt,below:22pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  {
    set page(paper:"a4",margin:(x:72pt,top:81.6pt,bottom:56pt))
    set par(leading:5pt,spacing:5pt,justify:false)
    let docket(k,x)=table(columns:(82pt,1fr),inset:(x:6pt,y:5pt),stroke:.55pt,align:center+horizon,tx(k,n:14pt),tx(x,n:14pt))
    grid(columns:(209pt,82pt,1fr),docket([项目编号],pv("project_number")),[],docket([项目年度],[2027]))
    v(46pt)
    align(center,tx([云南艺术基金],n:22pt,b:true))
    v(33pt)
    align(center,tx([舞台艺术创作资助项目申报表],n:22pt,b:true))
    context {
      // Preserve the source's fixed ordinary cover gap; let exceptionally long
      // titles or organisation names consume existing vertical whitespace.
      let title-extra = calc.max(0pt, measure(block(width:253pt,tx(meta.title,n:16pt,f:zh-kai))).height - 21pt)
      let org-extra = calc.max(0pt, measure(block(width:253pt,tx(org,n:16pt,f:zh-kai))).height - 21pt)
      v(calc.max(36pt,250pt - title-extra - org-extra))
    }
    cover([项 目 类 型],kind)
    v(22pt)
    cover([艺 术 门 类],val("art_kind"))
    v(16.4pt)
    cover([项 目 名 称],meta.title)
    v(16.4pt)
    cover([申 报 主 体],org)
    v(16.4pt)
    cover([填 表 日 期],pv("fill_date"))
    v(1fr)
    align(center,tx([云南艺术基金管理领导小组办公室 制],n:16pt,f:zh-kai))
    v(7pt)
    align(center,tx([2026 年 6 月],n:16pt,f:zh-kai))
  }
  {
    set page(paper:"a4",margin:(x:42.55pt,top:42.55pt,bottom:51pt),numbering:"1",footer-descent:32%)
    counter(page).update(1)
    set table(stroke:.6pt,inset:(x:7pt,y:8pt))
    title([一、申报主体])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      table(columns:(115pt,1fr,143pt,1fr),align:center+horizon,
        [单位或机构名称],table.cell(colspan:3,org),
        [组织机构类型],cert.at(0,default:""),[统一社会信用代码],cert.at(1,default:""),
        [成立时间],cert.at(2,default:""),[上级主管单位],cert.at(3,default:""),
        [所属区域],cert.at(4,default:""),[行政级别],cert.at(5,default:""),
        [在职员工总数（人）],stats.at(0,default:""),[高级职称人数（人）],stats.at(1,default:""),
        [包含艺术团体数（个）],stats.at(2,default:""),[展演场馆面积（平方米）],stats.at(3,default:""),
        [自有剧场座位数（个）],stats.at(4,default:""),[资产总额（万元）],stats.at(5,default:""),
        [法定代表人],representatives.at(0,default:""),[职务],representatives.at(1,default:""),
        [固定电话],representatives.at(2,default:""),[手机],representatives.at(3,default:""),
        [单位地址],table.cell(colspan:3,representatives.at(4,default:"")))
    }
    box-text({tx([项目主体艺术简历（不超过 500 字）]);parbreak();slot("organization-cv")},min:155pt)
    pagebreak(weak:true)
    block(sticky:true,below:8pt,align(center,tx([近 5 年来组织创作的舞台艺术作品参加重要演出活动和获奖情况],b:true)))
    table(columns:(43pt,1.4fr,.85fr,1fr,1fr),align:center+horizon,table.header([序号],[剧目或作品名称],[主办单位],[活动名称或获奖情况],[时间]),..numbered(lines("previous_productions",private:true),4,12))
    pagebreak(weak:true)
    title([二、数据表])
    table(columns:(166pt,1fr),align:left+horizon,
      table.header([项目类型（单选）],[艺术门类（单选）]),
      stack(dir:ttb,spacing:7pt,[#kinds.new #check(chosen=="new")],[#kinds.large #check(chosen=="large")]),
      marked(major,if chosen in ("new","large"){chosen-arts}else{()}),
      stack(dir:ttb,spacing:7pt,[#kinds.improve #check(chosen=="improve")],[#kinds.small #check(chosen=="small")]),
      marked(minor,if chosen in ("improve","small"){chosen-arts}else{()}))
    let contact(label,nm0,dept0,email0,r)=table(columns:(81pt,69pt,1fr,75pt,1fr),align:left+horizon,
      table.cell(rowspan:4,align:center+horizon,label),[姓名],nm0,[职称],r.at(0,default:""),
      [工作单位],dept0,[职务],r.at(1,default:""),
      [联系电话],r.at(2,default:""),[电子邮箱],email0,
      [通讯地址],table.cell(colspan:3,r.at(3,default:"")))
    table(columns:(118pt,1fr,132pt,1fr),align:left+horizon,
      [项目名称],table.cell(colspan:3,meta.title),
      [主题（多选）],table.cell(colspan:3,marked(themes,val("theme_choices").split("；"))),
      [题材],table.cell(colspan:3,marked(subjects,val("subject_choices").split("；"))),
      [改编作品],[是 #check(val("is_adaptation")=="yes")　否 #check(val("is_adaptation")=="no")],
      [演职人员数],[#project.at(0,default:"") 人],
      [关键词（不超过 5 个）],table.cell(colspan:3,val("stage_keywords")),
      [是否获得或申请其他财政资金支持],[是 #check(val("other_support")=="yes")　否 #check(val("other_support")=="no")],
      [获得财政资金资助金额],[#project.at(1,default:"") 万元],
      [获得或申请财政资金支持项目类别],table.cell(colspan:3,project.at(2,default:"")))
    {
      set text(size:10.5pt,top-edge:10.5pt)
      contact([项目负责人],nm(lead),unit(lead),lead.at("email",default:""),lead-data)
      contact([项目联系人],contact-a.at(4,default:""),contact-a.at(5,default:""),contact-a.at(6,default:""),contact-a)
      contact([财务联系人],contact-b.at(4,default:""),contact-b.at(5,default:""),contact-b.at(6,default:""),contact-b)
    }
    pagebreak(weak:true)
    title([三、项目论证])
    box-text({
      for (i,k,x) in (
        (1,[申报项目的主题思想、内容简介、艺术特色和价值意义。],slots.body),
        (2,[申报项目的前期准备情况。],slot("preparation")),
        (3,[完成申报项目的保障条件。],slot("support-conditions")),
      ){
        block(sticky:true,above:3pt,below:4pt,tx([#i. #k],b:true))
        x
      }
      tx([限 4000 字以内。],b:true)
    },min:158pt)
    let bib=slot("bibliography")
    if bib!=[]{render-bib(bib)}
    pagebreak(weak:true)
    title([四、项目主创人员])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      table(columns:(35pt,65pt,55pt,96pt,70pt,94pt,1fr),align:center+horizon,
        table.header([序号],[姓名],[省份],[工作单位],[职务/职称],[职责分工],[身份证号码]),
        ..range(calc.max(8,creators.len())).map(i=>{
          let a=creators.at(i,default:(:))
          let s=staff-data.at(i,default:())
          (str(i+1),nm(a),s.at(0,default:""),unit(a),s.at(1,default:""),s.at(2,default:""),s.at(3,default:""))
        }).flatten())
    }
    pagebreak(weak:true)
    title([五、实施计划])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      table(columns:(128pt,1fr),align:center+horizon,[项目实施周期],if schedule.at(0,default:"")==""{[2027-01-01 至 2027-12-31]}else{schedule.at(0)})
      table(columns:(128pt,1fr),align:center+horizon,table.header(table.cell(colspan:2,[第一阶段（创作生产）]),[实施阶段],[具体实施内容]),
        ..rows(lines("production_schedule"),2,3))
      table(columns:(124pt,1fr,106pt),align:center+horizon,
        table.header(table.cell(colspan:3,[第二阶段（演出计划）]),[首演日期],table.cell(colspan:2,schedule.at(1,default:"")),
          [演出实施阶段],[演出地点/场馆],[演出场次（场）]),
        ..rows(lines("performance_schedule"),3,4))
      table(columns:(128pt,1fr),align:center+horizon,table.header(table.cell(colspan:2,[第三阶段（结项验收）])),
        [结项日期],if schedule.at(2,default:"")==""{[2027-12-31]}else{schedule.at(2)},
        [预期目标],slot("overall-goal"))
      let effects=split("performance")
      table(columns:(128pt,1fr,1.4fr),align:center+horizon,table.header([], [绩效指标],[指标值和成果规格]),
        table.cell(rowspan:3,[项目绩效目标]),[创作作品],[大型/小型剧目 1 部，时长 #effects.at(0,default:"") 分钟],
        [演出场次],[#effects.at(1,default:"") 场],[观众人数],[#effects.at(2,default:"") 人次])
      table(columns:(128pt,1fr),align:center+horizon,table.header(table.cell(colspan:2,[第四阶段（结项后持续演出）])),
        [实施计划和保障措施],slot("continued-performance"))
    }
    pagebreak(weak:true)
    title([六、项目资金预算])
    let financing=split("financing")
    table(columns:(129pt,1fr),align:center+horizon,[申请项目资金],[#financing.at(0,default:"") 万元])
    table(columns:(140pt,1fr,102pt),align:center+horizon,
      table.header([部门预算经济科目],[内容说明],[金额（万元）]),
      ..([1. 差旅费],[2. 租赁费],[3. 会议费],[4. 专用材料费],[5. 劳务费],[6. 委托业务费],[7. 印刷费],[合计]).enumerate().map(((n,k))=>{
        let r=budgets.at(n,default:())
        (k,r.at(0,default:""),r.at(1,default:""))
      }).flatten())
    table(columns:(129pt,1fr),align:center+horizon,
      [获得其他财政资金补贴、奖励或政策支持],financing.at(1,default:""),
      [其他经费来源],financing.at(2,default:""),
      [预算总金额],[#financing.at(3,default:"") 万元])
  }
}
