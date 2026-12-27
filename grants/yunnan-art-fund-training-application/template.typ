#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let lead=aa.at(0,default:(:))
  let faculty=aa.slice(calc.min(1,aa.len()))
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
  let numbered(values,cols,n,blind-column:-1)=range(calc.max(n,values.len())).map(i=>{
    let r=values.at(i,default:())
    (str(i+1),..range(cols).map(j=>if blind and j==blind-column{""}else{r.at(j,default:"")}))
  }).flatten()
  let cert=split("organization_register",private:true)
  let stats=split("organization_stats",private:true)
  let representatives=split("organization_representative",private:true)
  let project=split("training_metrics")
  let contact-a=split("contact_info",private:true)
  let contact-b=split("finance_contact_info",private:true)
  let lead-data=split("lead_info",private:true)
  let staff-data=lines("teacher_details",private:true)
  let chosen=val("project_kind")
  let kind=if chosen=="management"{[经营管理人才]}else if chosen=="review"{[文艺评论人才]}else{[艺术创作人才]}
  let arts=("戏剧","音乐","舞蹈","舞台美术","绘画、雕塑、书法、篆刻、摄影","工艺美术","艺术管理","文化科技")
  let choices=val("art_fields").split("；")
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
    context {
    let cover-body(reduction:0pt,flex:false)={
    grid(columns:(209pt,82pt,1fr),docket([项目编号],pv("project_number")),[],docket([项目年度],[2027]))
    v(46pt)
    align(center,tx([云南艺术基金],n:22pt,b:true))
    v(33pt)
    align(center,tx([艺术人才培训资助项目申报表],n:22pt,b:true))
    v(250pt - reduction)
    cover([项 目 类 型],kind)
    v(22pt)
    cover([艺 术 门 类],val("art_fields"))
    v(16.4pt)
    cover([项 目 名 称],meta.title)
    v(16.4pt)
    cover([申 报 主 体],org)
    v(16.4pt)
    cover([填 表 日 期],pv("fill_date"))
    if flex{v(1fr)}
    align(center,tx([云南艺术基金管理领导小组办公室 制],n:16pt,f:zh-kai))
    v(7pt)
    align(center,tx([2026 年 6 月],n:16pt,f:zh-kai))
    }
    let h=measure(block(width:451.28pt,above:0pt,below:0pt,cover-body())).height
    cover-body(reduction:calc.min(180pt,calc.max(0pt,h - 704.29pt + 2pt)),flex:true)
    }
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
    block(sticky:true,below:8pt,align(center,tx([近 5 年来组织专业艺术人才培训活动情况],b:true)))
    table(columns:(43pt,1.4fr,.85fr,1fr,1fr),align:center+horizon,table.header([序号],[活动名称],[参训学员数量],[地点],[时间]),..numbered(lines("previous_training",private:true),4,12))
    pagebreak(weak:true)
    title([二、数据表])
    table(columns:(159pt,1fr),align:left+horizon,
      table.header([项目类型（单选）],[艺术门类（可多选）]),
      stack(dir:ttb,spacing:5pt,[艺术创作人才 #check(chosen not in ("management","review"))],[经营管理人才 #check(chosen=="management")],[文艺评论人才 #check(chosen=="review")]),
      {
        set text(size:10.5pt,top-edge:10.5pt)
        for a in arts{[#a #check(a in choices)　]}
        [其他 #check(val("art_other")!="")（注明 #val("art_other")）]
      })
    let contact(label,nm0,dept0,email0,r)=block(breakable:false,table(columns:(81pt,69pt,1fr,75pt,1fr),align:left+horizon,
      table.cell(rowspan:4,align:center+horizon,label),[姓名],nm0,[职称],r.at(0,default:""),
      [工作单位],dept0,[职务],r.at(1,default:""),
      [联系电话],r.at(2,default:""),[电子邮箱],email0,
      [通讯地址],table.cell(colspan:3,r.at(3,default:""))))
    table(columns:(118pt,1fr,132pt,1fr),align:left+horizon,
      [项目名称],table.cell(colspan:3,meta.title),
      [培训地点],project.at(0,default:""),[培训人数（人）],project.at(1,default:""),
      [培训总时长（天）],project.at(2,default:""),[集中培训时间（天）],project.at(3,default:""),
      [是否获得或申请其他财政资金支持],[是 #check(val("other_support")=="yes")　否 #check(val("other_support")=="no")],
      [获得财政资金资助金额],[#project.at(4,default:"") 万元],
      [获得或申请财政资金支持项目类别],table.cell(colspan:3,project.at(5,default:"")))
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
        (1,[申报项目的价值和意义。],slot("value")),
        (2,[完成申报项目的设施条件、师资力量和工作方案。],slots.body),
        (3,[申报项目的前期准备情况。],slot("preparation")),
        (4,[申报项目的成果形式。],slot("results")),
      ){
        block(sticky:true,above:3pt,below:4pt,tx([#i. #k],b:true))
        x
      }
      tx([限 4000 字以内。],b:true)
    },min:158pt)
    let bib=slot("bibliography")
    if bib!=[]{render-bib(bib)}
    pagebreak(weak:true)
    title([四、主要教师信息])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      table(columns:(35pt,68pt,90pt,72pt,67pt,83pt,1fr),align:center+horizon,
        table.header([序号],[姓名],[工作单位],[职务/职称],[专业方向],[身份证号码],[艺术简历（不超过 200 字）]),
        ..range(calc.max(8,faculty.len())).map(i=>{
          let a=faculty.at(i,default:(:))
          let s=staff-data.at(i,default:())
          (str(i+1),nm(a),unit(a),s.at(0,default:""),s.at(1,default:""),s.at(2,default:""),s.at(3,default:""))
        }).flatten())
    }
    pagebreak(weak:true)
    title([五、实施计划])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      table(columns:(128pt,1fr),align:center+horizon,[项目实施周期],if schedule.at(0,default:"")==""{[2027-01-01 至 2027-12-31]}else{schedule.at(0)})
      table(columns:(128pt,1fr),align:center+horizon,table.header(table.cell(colspan:2,[第一阶段（开班准备）]),[实施阶段],[具体实施内容]),
        ..rows(lines("opening_schedule"),2,3))
      table(columns:(112pt,1fr,1.3fr,69pt),align:center+horizon,
        table.header(table.cell(colspan:4,[第二阶段（培训计划）]),[首期开班日期],schedule.at(1,default:""),[培训时长（集中培训时长）],schedule.at(2,default:""),
          [培训实施阶段],[培训地点],[培训内容],[培训时长（天）]),
        ..rows(lines("training_schedule"),4,4))
      table(columns:(128pt,1fr),align:center+horizon,table.header(table.cell(colspan:2,[第三阶段（结项验收）])),
        [结项日期],if schedule.at(3,default:"")==""{[2027-12-31]}else{schedule.at(3)},
        [项目总体目标],slot("overall-goal"))
      let effects=split("performance")
      table(columns:(128pt,1fr,1.4fr),align:center+horizon,table.header([], [绩效指标],[指标值及成果规格]),
        table.cell(rowspan:2,[项目绩效目标]),[培养专业艺术人才],[#effects.at(0,default:"") 人],[创作作品],[#effects.at(1,default:"") 部（件）　#effects.at(2,default:"")])
    }
    pagebreak(weak:true)
    title([六、完整课程安排])
    table(columns:(43pt,1.15fr,1.55fr,1fr,.75fr,1.05fr),align:center+horizon,
      table.header([序号],[课程名称],[课程内容],[授课教师],[授课时长（课时）],[授课地点]),..numbered(lines("courses"),5,8,blind-column:2))
    pagebreak(weak:true)
    title([七、项目资金预算])
    let financing=split("financing")
    table(columns:(129pt,1fr),align:center+horizon,[申请项目资金],[#financing.at(0,default:"") 万元])
    table(columns:(140pt,1fr,102pt),align:center+horizon,
      table.header([部门预算经济科目],[内容说明],[金额（万元）]),
      ..([1. 差旅费],[2. 租赁费],[3. 会议费],[4. 培训费],[5. 专用材料费],[6. 劳务费],[7. 委托业务费],[8. 印刷费],[合计]).enumerate().map(((n,k))=>{
        let r=budgets.at(n,default:())
        (k,r.at(0,default:""),r.at(1,default:""))
      }).flatten())
    table(columns:(129pt,1fr),align:center+horizon,
      [获得其他财政资金补贴、奖励或政策支持],financing.at(1,default:""),
      [其他经费来源],financing.at(2,default:""),
      [预算总金额],[#financing.at(3,default:"") 万元])
  }
}
