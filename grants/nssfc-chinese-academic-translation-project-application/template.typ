#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let blind = meta.at("is_blind",default:false)
  let names = if blind {()} else {meta.at("authors",default:())}
  let a = names.at(0,default:(:))
  let val(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:[])
  let has(v) = v not in ("",[],none)
  let nm(n) = n.at("name",default:"")
  let org(n)=n.at("affiliation_list",default:()).map(x=>x.name).dedup().join("；")
  let journ = val("category") == "journal"
  let t(sz,x,f:zh-serif,w:"regular")=text(font:f,size:sz,top-edge:sz,bottom-edge:0pt,weight:w,x)
  let title(x,size:12pt)=block(sticky:true,above:0pt,below:9pt,pad(left:17.7pt,t(size,x,f:zh-sans)))
  let sub(x)=block(sticky:true,above:4pt,below:4pt,t(10pt,x,w:"bold"))
  let bdc(x)=table.cell(fill:rgb("#ededed"),x)
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let narrative(x)={
    set par(first-line-indent:(amount:20pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    x
  }
  let panel(prompt,x,min:0pt)=context {
    let shown = {
      block(width:100%,fill:rgb("#ededed"),inset:(x:5.5pt,y:5pt),t(10pt,prompt))
      narrative(x)
    }
    let used = measure(block(width:477pt,shown)).height
    let flow=used+12pt >= min or has-note(x)
    block(width:100%,height:if flow {auto}else{min},breakable:flow,
      stroke:.5pt,inset:(x:0pt,y:0pt),{
        block(width:100%,fill:rgb("#ededed"),inset:(x:5.5pt,y:5pt),t(10pt,prompt))
        pad(x:5.5pt,narrative(x))
      })
  }
  let yesno(k)=if val(k)=="yes" {[是☑　否□]}else if val(k)=="no" {[是□　否☑]}else{[是□　否□]}
  set document(title:meta.title,author:names.map(nm))
  set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"zh")
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show std.heading: set text(size:10pt)
  show heading:set block(sticky:true,above:9pt,below:7pt)
  show table:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image): it=>context {
    let line = text.size + par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else{set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  if not blind {
    {
      set page(paper:"a4",margin:(left:74pt,right:74pt,top:61.3pt,bottom:76pt))
      set par(justify:false,leading:4pt,spacing:4pt)
      align(right,table(columns:(54pt,106pt),align:center+horizon,inset:(x:0pt,y:10.6pt),stroke:.5pt,t(10.5pt,[编号]),[]))
      v(75pt)
      align(center,t(24pt,[国家社科基金中华学术外译项目],w:"bold"))
      v(69.6pt)
      align(center,t(24pt,[申    请    书],w:"bold"))
      let rows=(([成果中文名],meta.title),([项目文版],val("edition_language")),([申报类别],if journ{[学术期刊类]}else{[学术著作类]}),([学科分类],val("discipline")),([申请人姓名],nm(a)),([申请人责任单位],if has(val("applicant_org")){val("applicant_org")}else{org(a)}),([出版责任单位],val("publishing_org")))
      context {
        let tall = rows.any(p=>measure(t(16pt,p.at(1))).width > 300pt)
        v(if tall{71pt}else{85pt})
        pad(left:12.8pt,grid(columns:(145pt,1fr),row-gutter:if tall{12pt}else{21pt},align:left+horizon,
          ..rows.map(p=>(t(16pt,p.at(0)),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:6pt),t(16pt,p.at(1))))).flatten()))
      }
      v(1fr)
      align(center,t(16pt,[全国哲学社会科学工作办公室]))
      v(9pt)
      align(center,t(16pt,[2026 年 9 月修订]))
    }
  }
  {
    set page(paper:"a4",margin:(x:52.9pt,top:45.4pt,bottom:65.6pt),footer:align(center,t(9pt,context counter(page).display("1"),f:latin-serif)))
    title([二、申报成果简介])
    panel(if journ {[介绍创刊宗旨与基本情况、编辑出版规范和国际传播特色，限 3000 字。]}else{[介绍原著的核心内容、学术价值及译介意义。已有推荐范围可简写，1000 字以内；其余 2000 字以内。]},s("body"),min:665pt)
    pagebreak(weak:true)
    title([三、团队和翻译/编辑组织方案],size:14pt)
    sub([（一）项目分工])
    set table(stroke:.5pt,inset:(x:5.5pt,y:5pt),align:left+horizon)
    if journ {
      table(columns:(1fr,95pt,95pt),bdc([编委会核心成员数]),bdc([中国籍（人）]),bdc([外籍（人）]),[],val("domestic_editor_count"),val("foreign_editor_count"))
    } else {
      table(columns:(1fr,135pt),bdc([申请人在项目中是否承担主译工作]),yesno("lead_translator"),bdc([是否配备母语合作译者]),yesno("native_translator"),bdc([是否配备母语审校人员]),yesno("native_reviewer"))
    }
    let members=names.slice(calc.min(1,names.len()),calc.min(6,names.len()))
    if members.len()>0 {
      sub([（二）项目团队主要成员信息])
      table(columns:(47pt,1fr,1fr,1fr,1fr,1fr),align:center+horizon,
        table.header(bdc([]),..range(1,6).map(i=>bdc([团队成员 #i]))),
        bdc([姓名]),..range(0,5).map(i=>nm(members.at(i,default:(:)))),
        bdc([分工]),..range(1,6).map(i=>val("member_"+str(i)+"_assignment")),
        bdc([电话]),..range(0,5).map(i=>members.at(i,default:(:)).at("phone",default:"")))
      table(columns:(47pt,1fr,120pt),table.header(bdc([成员]),bdc([工作单位]),bdc([所在国家或地区])),
        ..members.enumerate().map(((i,m))=>(str(i+1),org(m),val("member_"+str(i+1)+"_country"))).flatten())
    }
    panel(if journ {[（三）团队和编辑组织方案。说明选题组稿、原创与译文比例、国际编委与国际编辑协作，限 2000 字。]}else{[（三）团队和翻译组织方案。介绍团队学术和语种基础、既有译介、译稿标准和各环节分工，限 2000 字。]},s("team-plan"),min:120pt)
    pagebreak(weak:true)
    title([四、国外出版组织方案],size:10.5pt)
    sub([（一）国外出版机构信息（学术期刊在国内出版时不填）])
    table(columns:(95pt,1fr,76pt,1fr),align:left+horizon,
      bdc([机构中文名称]),table.cell(colspan:3,val("chinese_press")),
      bdc([机构外文名称]),table.cell(colspan:3,val("foreign_press")),
      bdc([所在国家]),val("country"),bdc([所在城市]),val("city"),
      bdc([通讯地址]),table.cell(colspan:3,val("press_address")),
      bdc([机构网址]),table.cell(colspan:3,val("press_website")),
      bdc([联系人]),if blind{[] }else{val("press_contact")},bdc([职务]),val("press_role"),
      bdc([部门]),table.cell(colspan:3,val("press_department")),
      bdc([电话]),if blind{[]}else{val("press_phone")},bdc([邮箱]),if blind{[]}else{val("press_email")},
      bdc([预计发行量（册）]),val("print_run"),bdc([发行商]),val("distributor"),
      bdc([纸质发行地区]),val("print_markets"),bdc([数字发行平台]),val("digital_platform"))
    panel([（二）国外出版机构介绍：出版范围、语种、发行特色及影响，指导目录内 1000 字以内、其余 2000 字以内。],s("publisher-introduction"),min:180pt)
    panel([（三）编辑出版流程：各环节权责与编、译、学协同组织，500 字以内。],s("production-process"),min:120pt)
    pagebreak(weak:true)
    title([五、宣传推广组织方案])
    panel(if journ{[简述建设目标、举措及国际学术平台发行推广计划，2000 字以内。]}else{[简述学术研讨、出版后的传播推广方案与预期效果，2000 字以内。]},{
      s("promotion-plan")
      if has(s("bibliography")){render-bib(s("bibliography"))}
    },min:510pt)
  }
}
