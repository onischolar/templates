#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let pr(k)=if named {get(k)} else {""}
  let next()=pagebreak(weak:true)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let title(t,size:16pt,face:hei)=align(center,text(font:face,size:size,weight:"bold",t))
  let folio(fmt)=context align(center,text(font:song,size:9pt,numbering(fmt,counter(page).get().first())))
  let hdr=align(center,{
    text(font:song,size:10.5pt,[江西理工大学 #get("cohort") 届本科毕业#if get("manuscript")=="design" [设计] else [论文]])
    v(2pt)
    line(length:100%,stroke:.45pt)
  })
  let field(t,vv)=grid(columns:(72pt,1fr),align:(left+bottom,center+bottom),[#t：],
    block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),[#vv]))
  let kw(english:false)={
    let terms=if english {meta.keywords_en_list} else {meta.keywords_list}
    if terms.len()>0 {
      v(20pt)
      let label=if english {[Keywords:]} else {[关键词：]}
      grid(columns:(auto,1fr),text(font:if english {latin-serif} else {hei},weight:"bold",label),
        terms.join(if english {"; "} else {"；"}))
    }
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none,header-ascent:10.4mm,footer-descent:7.9mm)
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:hei,size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:8pt)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>context numbering("1-1",calc.max(1,counter(heading).get().first()),n))
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>context numbering("1-1",calc.max(1,counter(heading).get().first()),n))
  show figure.where(kind:table):set text(size:10.5pt)
  set math.equation(numbering:n=>context numbering("（1-1）",calc.max(1,counter(heading).get().first()),n))
  show footnote.entry:set text(font:song,size:9pt)
  {
    set par(first-line-indent:0pt)
    v(51pt)
    block(inset:(left:35.4pt),image("emblem.jpg",width:58.1pt,height:58.1pt,alt:"江西理工大学校徽"))
    v(6pt)
    align(center,image("wordmark.jpg",width:180pt,alt:"江西理工大学"))
    v(31pt)
    title([本科毕业论文（设计）],size:34pt)
    v(20pt)
    align(center,line(length:375pt,stroke:.45pt))
    v(17pt)
    align(center,line(length:375pt,stroke:.45pt))
    v(14pt)
    align(center,block(width:288pt,{
      set text(size:12pt,weight:"bold")
      let shortfield(t,val)=grid(columns:(60pt,1fr),align:(left+bottom,center+bottom),[#t：],
        block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),[#val]))
      let pair(a,av,b,bv)=grid(columns:(1fr,1fr),gutter:13pt,shortfield(a,av),shortfield(b,bv))
      field("题　目",meta.title)
      v(8pt)
      field("专题题目",get("special_title"))
      v(18pt)
      for (a,b) in (("学　院",get("school")),("专　业",get("major")),("班　级",pr("class_name"))) {
        field(a,b)
        v(8pt)
      }
      grid(columns:(118pt,1fr),gutter:13pt,shortfield("学　号",pr("student_code")),shortfield("学　生",names.join("、")))
      v(8pt)
      pair("指导教师",pr("advisor"),"职　称",pr("advisor_title"))
      v(8pt)
      pair("指导教师",pr("co_advisor"),"职　称",pr("co_advisor_title"))
      v(8pt)
      field("时　间",get("submit_date"))
    }))
  }
  if named {
    next()
    if "declaration" in slots {slots.declaration}
    else {
      title([独创性声明],size:18pt)
      v(29pt)
      {
        set text(size:16pt)
        set par(leading:8pt,spacing:8pt)
        [本人郑重声明，所呈交的论文（设计）是我本人在指导教师的指导下进行的研究工作并取得的研究成果。尽我所知，除了中文特别加以标注和致谢的地方外，论文（设计）中没有抄袭、剽窃其他人已经发表或撰写的研究成果，也不存在为获得江西理工大学或其他教育机构的学位或证书所使用过的材料。为本论文（设计）的完成给予过的帮助、做出过的贡献均已在论文（设计）中做了明确的说明并表示了谢意。]
        v(20pt)
        align(center,[签名：　　　　　日期：　　　　　])
        v(25pt)
        title([关于论文（设计）使用授权的说明],size:18pt)
        v(20pt)
        [本人完全了解江西理工大学有关保留、使用毕业论文（设计）的规定，即：学校有权保留送交论文（设计）的原件，允许论文（设计）被查阅和借阅；学校可以公布论文（设计）的全部或部分内容，可以影印、缩印或其他复制手段保存论文（设计）。即使是保密的论文（设计）解密后也应遵守项规定。]
        v(20pt)
        align(center,[签名：　　　　　日期：　　　　　])
      }
    }
  }
  if "abstract" in slots {
    next()
    title([摘　　要],size:16pt)
    v(20pt)
    slots.abstract
    {set par(first-line-indent:0pt); kw()}
  }
  if "abstract-en" in slots {
    next()
    set text(font:latin-serif+zh-serif)
    title([ABSTRACT],size:16pt,face:latin-serif)
    v(20pt)
    slots.at("abstract-en")
    {set par(first-line-indent:0pt); kw(english:true)}
  }
  next()
  set page(numbering:"I",footer:folio("I"))
  counter(page).update(1)
  title([目　　录],size:16pt)
  v(20pt)
  {
    set par(first-line-indent:0pt)
    show outline.entry:set text(font:song,size:14pt)
    show outline.entry.where(level:1):set text(size:15pt)
    pad(left:2em,outline(title:none,depth:2,indent:1em))
  }
  next()
  set page(header:hdr,numbering:"1",footer:folio("1"))
  counter(page).update(1)
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 { [第#numbering("一",a.first())章　　] } else { numbering("1.1",..a) }
    })
    show heading.where(level:1):it=>{
      if counter(heading).at(it.location()).first()>1 {next()}
      v(18pt)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    slots.body
  }
  if slots.bibliography!=none {
    next()
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {
    next()
    heading(numbering:none)[附　　录]
    {set heading(outlined:false);slots.appendix}
  }
  if named and "acknowledgements" in slots {
    next()
    heading(numbering:none)[致　　谢]
    slots.acknowledgements
  }
}
