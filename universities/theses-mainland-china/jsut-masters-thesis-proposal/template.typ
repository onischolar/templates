#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let song = zh-fangsong
  let black = latin-serif.slice(0, 2) + zh-sans
  let blind=meta.is_blind
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let priv(k)=if blind{""}else{g(k)}
  let n=if blind{()}else{meta.authors.map(a=>a.name)}
  let pro=g("degree_type")=="professional"
  let s(k)=slots.at(k,default:[])
  let keys=meta.at("keywords_list",default:())
  set document(title:meta.title,author:n)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  let txt(c,size:12pt,b:false,font:song)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
  let ctr(c,k:16pt,b:true)=align(center,txt(c,size:k,b:b,font:black))
  page(paper:"a4",margin:0pt,header:none,footer:none,{
    place(top+left,dx:111.05pt,dy:74.9pt,image("wordmark.jpeg",width:373.2pt,height:89.85pt,fit:"stretch", alt: "江苏理工学院校徽及中英文校名"))
    place(top+center,dy:204pt,ctr(if pro {[专业学位研究生学位论文开题报告]}else{[学术学位研究生学位论文开题报告]},k:28pt))
    let rule(v)=block(width:252pt,height:24pt,stroke:(bottom:.6pt),inset:(bottom:2pt),align(bottom+center,txt(v,size:16pt)))
    place(top+left,dx:108pt,dy:362pt,grid(columns:(102pt,252pt),rows:(54pt,)*(if pro{7}else{6}),align:(bottom+left,bottom+left),
      txt([学　　　号],size:16pt,b:true,font:black),rule(priv("student_id")),
      txt([姓　　　名],size:16pt,b:true,font:black),rule(n.join("、")),
      txt([专　　　业],size:16pt,b:true,font:black),rule(g("major")),
      txt([培 养 学 院],size:16pt,b:true,font:black),rule(g("school")),
      txt([研 究 方 向],size:16pt,b:true,font:black),rule(g("direction")),
      txt([校 内 导 师],size:16pt,b:true,font:black),rule(priv("advisor")),
      ..(if pro{(txt([校 外 导 师],size:16pt,b:true,font:black),rule(priv("external_advisor")))}else{()}),
    ))
    place(top+center,dy:774pt,ctr([研究生院制],k:16pt))
  })
  let sheet=(paper:"a4",margin:(x:56.75pt,top:56.7pt,bottom:64pt),header:none,footer:none)
  set page(..sheet)
  let next()=pagebreak(weak:true)
  v(36pt)
  ctr([填　表　说　明],k:22pt)
  v(35pt)
  {
    set text(font:black,size:14pt)
    set par(first-line-indent:(amount:1.5em,all:true),leading:24.6pt,spacing:24.6pt)
    [1. 学位论文开题报告应按要求逐项认真填写，各栏空格不够时请自行加页，内容须真实、完整、准确。];parbreak()
    [2. 研究生学位论文开题报告必须用计算机输入、A4纸双面打印于左侧装订成册。字体设置为仿宋GB2312、小四号，行间距设置为固定值20磅。];parbreak()
    [3. 此表由学生、指导教师、开题小组填写，研究生培养学院审查后，由学院留存。];parbreak()
    [4. “参考文献”著录按照国家标准GB/T 7714-2015执行。]
  }
  next()
  let foot=context ctr(counter(page).display(),k:11pt,b:false)
  set page(..sheet,numbering:"1",footer:foot,footer-descent:22pt)
  counter(page).update(1)
  let frame(c)=pad(x:3.4pt,block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.55pt,inset:5.45pt,c))
  let head(c,k:14pt)=block(width:100%,above:0pt,below:5pt,sticky:true,txt(c,size:k,b:true,font:black))
  let lab(c)=txt(c,b:true,font:black)
  let boxchoice(c,k,v)=box([#box(width:7.5pt,height:7.5pt,stroke:.56pt,align(center+horizon,if g(k)==v{txt([√],size:7pt)}else{[]})) #c])
  let choices(k,items)=items.map(((v,c))=>boxchoice(c,k,v)).join([　　])
  let col(items)=stack(spacing:11.2pt,..items.map(((v,c))=>boxchoice(c,"topic_source",v)))
  let cell=table.cell
  head([一、基本信息],k:12pt)
  table(columns:(31pt,83.8pt,1fr),rows:(34pt,34pt,182.6pt,..(if pro{(51pt,)}else{()}),45.3pt,45.4pt,45.3pt),align:(center+horizon,center+horizon,left+horizon),stroke:.58pt,inset:4pt,
    cell(rowspan:if pro{7}else{6},[]),lab([论文题目]),meta.title,
    lab([论文关键词]),if keys in (none,()){[]}else{keys.join("；")},
    lab([论文选题来源#linebreak()（单选）]),
    grid(columns:(183pt,1fr),align:top+left,
      col((("nkrd",[国家重点研发计划]),("moe",[教育部人文、社会科学研究项目]),("ministry",[中央、国家各部门项目]),("int",[国际合作研究项目]),("enterprise",[企、事业单位委托项目]),("school",[学校自选项目]),("unfunded",[非立项]))),
      col((("nssf",[国家社科规划、基金项目]),("nsfc",[国家自然科学基金项目]),("province",[省（自治区、直辖市）项目]),("hmt",[与港、澳、台合作研究项目]),("foreign",[外资项目]),("defense",[国防项目]),("other",[其他]))),
    ),
    ..(if pro{(lab([学位论文形式]),grid(columns:(1fr,1fr,1fr),row-gutter:8pt,
      boxchoice([产品研发],"thesis_form","product"),boxchoice([工程设计],"thesis_form","design"),boxchoice([工程/项目管理],"thesis_form","engineering"),
      boxchoice([应用研究],"thesis_form","applied"),boxchoice([调研报告],"thesis_form","survey"),boxchoice([其他],"thesis_form","other")))}else{()}),
    lab([学位论文类型]),choices("thesis_kind",(("basic",[基础研究]),("applied",[应用研究]),("mixed",[综合研究]),("other",[其它]))),
    lab([选题方式]),choices("topic_method",(("recommended",[导师推荐]),("student",[研究生自选]))),
    lab([论文选题项目#linebreak()是否涉密]),choices("confidentiality",(("yes",[是]),("no",[否]))),
  )
  set heading(numbering:"1.1")
  show heading:set text(font:black,size:12pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  let write(c)={set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true);c}
  let details(k,prompt,min)=frame({
    if prompt!=[]{txt(prompt);parbreak()}
    if s(k)==[]{v(min)}else{
      context{let t=write(s(k));let used=measure(t,width:463pt).height;t;if used < min{v(min - used)}}
    }
  })
  v(4pt);head([二、选题依据])
  frame({
    [（内容包括课题来源、研究背景及意义、国内外研究现状及分析、主要参考文献目录）];parbreak()
    if s("body")==[]{v(if pro{147pt}else{198pt})}else{write(s("body"))}
    if s("bibliography")!=[]{v(9pt);lab([主要参考文献]);parbreak();render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)}
  })
  next()
  head([三、研究内容，研究目标，拟解决的关键问题以及方法])
  details("objectives",[],199pt)
  v(11pt)
  head([四、研究方案])
  details("methods",[（拟采取的研究方案及可行性分析）],178pt)
  v(11pt)
  head([五、课题创新点])
  details("innovation",[（说明研究内容、拟采用的研究方法、技术路线或预期成果中有哪些创新之处）],128pt)
  next()
  head([六、研究进度安排和预期成果（论文、专利等）、经费预算])
  details("schedule",[（查阅资料和选题、文献综述、开题答辩、调查研究、论文写作、论文初稿、论文定稿等时间安排，完成成果情况；研究经费预算计划和落实情况）],266pt)
  v(9pt)
  head([七、课题已有研究工作基础])
  details("foundation",[（与本课题有关的研究工作积累和已取得的研究工作成绩（特别是前期探索、实验结果等））],252pt)
  if not blind {
    next()
    let sign(c)=block(width:100%,breakable:false,above:13pt,align(center,[#c　　　年　　月　　日]))
    let opinion(k,text,sig,height)=frame({
      lab(text);parbreak()
      if s(k)==[]{v(height)}else{write(s(k))}
      block(inset:(left:18pt,y:10pt),choices("",(("approval",[同意开题]),("denial",[不同意开题]))))
      sign(sig)
    })
    head([八、导师意见])
    opinion("advisor-comments",[校内导师意见：（导师对研究生开题报告的各项准备情况、选题、内容框架、研究方法、预期目标等作出评价，并给出是否同意研究生参加开题报告会的意见）],[校内导师签字：],319pt)
    if pro{
      next()
      opinion("external-adviser-comments",[校外导师意见：（从行业实践角度对选题的应用价值、技术可行性、实践创新性等作出评价，并给出是否同意研究生参加开题报告会的意见）],[校外导师签字：],173pt)
    }
    if not pro and s("external-adviser-comments")!=[]{block(width:100%,above:6pt,below:6pt,[校外导师意见在专业学位开题报告中输出；适用时请选择专业学位。])}
    if not pro{next()}else{v(10pt)}
    head([九、开题审核])
    frame({
      grid(columns:(1fr,1fr),[开题报告地点： #g("meeting_place")],[开题报告时间： #g("meeting_date")])
      parbreak()
      [注：以下第一行填入开题考核小组组长]
    })
    pad(x:3.4pt,table(columns:(58pt,1fr,1fr,1.5fr,1fr),rows:(23.8pt,23pt,23pt,23pt,23pt,23pt,23pt),stroke:.55pt,inset:4pt,align:center+horizon,
      cell(rowspan:7,[开题考#linebreak()核小组#linebreak()成员]),
      [姓名],[职称],[工作单位],[签字],..range(24).map(_=>[]),
    ))
    frame({
      lab([考核小组审核意见：]);parbreak()
      if s("panel-comments")==[]{v(120pt)}else{write(s("panel-comments"))}
      block(inset:(left:32pt,y:10pt),[结果： #choices("",(("approval",[通过]),("denial",[不通过])))])
      sign([考核小组组长签字：])
    })
    frame({
      lab([学院意见：]);parbreak()
      if s("school-comments")==[]{v(64pt)}else{write(s("school-comments"))}
      sign([分管院长签字：　　 （盖章）])
    })
  }
}
