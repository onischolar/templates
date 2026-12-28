#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(key)=meta.at(key,default:"")
  let s(key)=slots.at(key,default:none)
  let present(value)=value not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let contributors=if signed {meta.authors}else{()}
  let affiliations=contributors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(present).dedup()
  let english-authors = contributors.filter(a => present(a.at("name_en", default: "")))
  let byline(en:false)=(if en { english-authors } else { contributors }).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    let cor=a.at("corresponding",default:false)
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and idx.len()>0 or cor {super([#if units.len()>1 {idx.join(",")}#if cor {"**"}])}]
  }).join(if en {", "}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(x=>x.name==u and present(x.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{[；]})
  let frame=(paper:"a4",margin:(left:62.35pt,right:56.7pt,top:56.7pt,bottom:56.7pt),numbering:none)
  set document(title:meta.title,author:contributors.map(a=>a.name))
  set page(..frame,columns:1)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let para(c,font:zh-serif,size:10pt,weight:"regular",leading:4pt,pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:pos==left)
    align(pos,c)
  })
  para([#meta.title#if signed and present(m("funding")) {super("*")}],font:zh-strong,size:20pt,above:9pt,below:17pt,leading:8pt,sticky:true)
  if contributors.len()>0 {
    para(byline(),font:zh-fangsong,size:14pt,below:4pt,sticky:true)
  }
  if units.len()>0 {
    para(addresses(),font:zh-kai,size:10.5pt,below:12pt)
  }
  let foot-fields=(("funding","基金项目"),("author_bio","作者简介"),("received_date","收稿日期"),("corresponding_bio","通信作者"))
  if signed and (foot-fields.any(((k,l))=>present(m(k))) or contributors.any(a=>present(a.at("email",default:"")))) {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for (k,l) in foot-fields {
        if present(m(k)) {
          block([#if k=="funding" {"* "}else if k=="corresponding_bio" {"** "}#text(font:zh-strong)[#l：]#m(k)])
        }
      }
      let emails=contributors.map(a=>a.at("email",default:"")).filter(present).dedup()
      if emails.len()>0 {block([E-mail: #emails.join("; ")])}
    })
    counter(footnote).update(0)
  }
  if present(s("abstract")) {
    para([#text(font:zh-strong,size:9pt)[摘 要：]#s("abstract")],font:zh-fangsong,size:9.5pt,leading:5.5pt,below:2pt)
  }
  if meta.keywords_list.len()>0 {
    para([#text(font:zh-strong,size:9pt)[关键词：]#meta.keywords_list.join("；")],font:zh-fangsong,size:9.5pt,below:2pt)
  }
  let codes=(("classification","中图分类号"),("document_code","文献标志码")).filter(((k,l))=>present(m(k)))
  if codes.len()>0 {para(codes.map(((k,l))=>[#text(font:zh-strong)[#l：]#m(k)]).join([　　]),size:9pt,below:2pt)}
  if present(m("doi")) {para([#text(font:zh-strong)[DOI：]#m("doi")],size:9pt,below:4pt)}
  if present(m("title_en")) or present(s("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if present(m("title_en")) {para(m("title_en"),font:latin-serif,size:15pt,weight:"bold",above:10pt,below:13pt,leading:6pt,sticky:true)}
    if english-authors.len() > 0 {para(byline(en:true),font:latin-sans,size:11pt,below:3pt,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or affiliations.any(a => present(a.at("name_en", default: "")))) {para(text(style:"italic",addresses(en:true)),font:latin-serif,size:10.5pt,below:12pt)}
    if present(s("abstract-en")) {para([#text(font:latin-sans)[Abstract:] #s("abstract-en")],font:latin-serif,leading:5pt,below:4pt)}
    if meta.keywords_en_list.len()>0 {para([#text(font:latin-sans)[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,leading:5pt,below:5pt)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body==first.body {[]}else{it}
  show heading.where(level:3):it=>text(font:zh-kai,size:10.5pt)[
    #if it.numbering!=none {context numbering(it.numbering,..counter(heading).at(it.location()))} #it.body#h(1em)
  ]
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  let two=present(body) and (present(s("abstract")) or present(s("abstract-en")) or contributors.len()>0 or present(m("title_en")))
  set page(..frame,columns:2) if two
  set columns(gutter:18.4pt)
  if present(body) {oni-run-in-headings(body,levels:(3,))}
  if present(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        oni-run-in-headings(appendix-content,levels:(3,))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if signed and present(s("acknowledgements")) {para([致谢：#s("acknowledgements")])}
  let refs=s("bibliography")
  if present(refs) {
    para([参考文献：],font:zh-strong,size:10.5pt,above:12pt,sticky:true)
    render-bib(refs,size:7.5pt,leading:5pt,entry-spacing:5pt)
  }
}
