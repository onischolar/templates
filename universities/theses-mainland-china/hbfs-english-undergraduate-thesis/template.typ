#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let ns=if named {meta.authors.map(a=>a.name)} else {()}
  let ge(k)=meta.at(k,default:"")
  let english-title=if ge("title_en")!="" {ge("title_en")} else {ge("title-en")}
  let pr(k)=if named {ge(k)} else {""}
  let f=latin-serif+zh-serif
  let next()=pagebreak(weak:true)
  let ht(t,size:15pt,face:f)=align(center,text(font:face,size:size,weight:"bold",t))
  let field(t,value)=grid(columns:(72pt,1fr),align:(left+bottom,center+bottom),
    [#t：],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),[#value]))
  let page-foot(fmt)=context align(right,text(font:f,size:9pt,numbering(fmt,counter(page).get().first())))
  let head=align(center,{
    text(font:zh-serif,size:9pt,[湖北经济学院法商学院本科毕业论文（设计）])
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),numbering:none,header-ascent:9mm,footer-descent:10mm)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,leading:9pt,spacing:9pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:f,size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:9pt)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:17pt)
  show heading.where(level:2):set block(above:17pt,below:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set text(font:f,size:10.5pt)
  {
    set par(justify: false, first-line-indent:0pt)
    grid(columns:(1fr,1fr),align:(left,right),text(font:zh-sans,size:10.5pt,[#ge("cohort") 届普通本科毕业论文（设计）]),
      text(size:10.5pt,[存档编号：#pr("record_id")]))
    v(64pt)
    align(center,image("wordmark.jpg",width:398pt,alt:"湖北经济学院法商学院"))
    v(13pt)
    ht([本科毕业论文（设计）],size:36pt,face:zh-sans)
    v(37pt)
    align(center,block(width:340pt,{
      set text(font:zh-serif,size:18pt,weight:"bold")
      field("题目",meta.title)
    }))
    v(70pt)
    align(center,block(width:281pt,{
      set text(font:zh-serif,size:15pt,weight:"bold")
      for (k,vv) in (("专　　业",ge("major")),("系（部）","文法系"),("年　　级",ge("grade")),
        ("学　　号",pr("student_code")),("姓　　名",ns.join("、")),("指导教师",pr("advisor")),("职　　称",pr("advisor_title"))) {
        field(k,vv)
        v(7pt)
      }
    }))
  }
  next()
  {
    set par(justify: false, first-line-indent:0pt)
    v(17pt)
    ht(if english-title=="" {meta.title} else {english-title},size:26pt)
    if named {
      v(60pt)
      align(center,text(size:14pt,[By]))
      v(19pt)
      align(center,text(size:14pt,if pr("english_author")=="" {ns.join(", ")} else {pr("english_author")}))
    }
    v(1fr)
    align(center,text(size:14pt,[
      A thesis #linebreak()
      submitted in partial fulfillment #linebreak()
      of the requirements for the degree of #linebreak()
      Bachelor of Arts in the English Department of Law and Business #linebreak()
      College of Hubei University of Economics
    ]))
    if ge("submit_date")!="" {v(12pt); align(center,text(size:14pt,ge("submit_date")))}
    v(75pt)
  }
  if named {
    next()
    ht([毕业设计（论文）原创性声明],size:16pt,face:zh-sans)
    v(21pt)
    if "declaration" in slots {slots.declaration}
    else {
      [本人声明：所呈交的毕业设计（论文）是本人在老师指导下独立进行研究所取得的研究成果。尽我所知，除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的成果作品。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
      v(29pt)
      align(center,[作者签名：　　　　　　　　　#linebreak()日期：　　　　年　　月　　日])
    }
  }
  next()
  set page(header:head)
  ht([Table of Contents],size:15pt)
  v(15pt)
  {
    set par(first-line-indent:0pt)
    outline(title:none,depth:3,indent:1.5em)
  }
  next()
  set page(numbering:"i",footer:page-foot("i"))
  counter(page).update(1)
  if "abstract-en" in slots {
    heading(numbering:none)[Abstract]
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0 {
      v(12pt)
      set par(first-line-indent:0pt)
      [#text(weight:"bold",size:14pt,[Key words:]) #meta.keywords_en_list.join("; ")]
    }
    next()
  }
  if "abstract" in slots {
    {show heading.where(level:1):set text(font:zh-sans); heading(numbering:none)[摘　　要]}
    text(font:zh-serif,slots.abstract)
    if meta.keywords_list.len()>0 {
      v(12pt)
      set par(first-line-indent:0pt)
      [#text(weight:"bold",font:zh-sans,size:14pt,[关键词：])#meta.keywords_list.join("；")]
    }
    next()
  }
  set page(numbering:"1",footer:page-foot("1"))
  counter(page).update(1)
  if "introduction" in slots {
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{heading(numbering:none)[Introduction];intro-content}
    next()
  }
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 {numbering("1.",a.first())} else {numbering("1.1",..a)}
    })
    show heading.where(level:1):h=>{
      if counter(heading).at(h.location()).first()>1 {next()}
      h
    }
    slots.body
  }
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { next();heading(numbering:none)[Conclusion];slots.conclusion }}
  if slots.bibliography not in (none,[]) {
    next()
    heading(numbering:none)[Bibliography]
    {set par(first-line-indent:0pt,leading:9pt,spacing:9pt);slots.at("bib_manual", default: none)}
    let es=slots.bib_entries
    let ordered=es.filter(e=>e.lang!="zh")+es.filter(e=>e.lang=="zh")
    oni-bib-default(entries:ordered.enumerate().map(((i,e))=>e+(label:[\[#(i + 1)\]])),leading:9pt,entry-spacing:9pt)
  }
  if named and "acknowledgements" in slots {next();heading(numbering:none)[Acknowledgements];slots.acknowledgements}
  if "appendix" in slots {next();heading(numbering:none)[Appendix];slots.appendix}
}
