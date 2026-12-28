#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("ethics","anonymous_ethics"), ("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let all-affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=all-affiliations.map(u=>u.name).filter(has).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ns=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ns.len()>0 {super(ns.join(","))}]
  }).join(if en {", "}else{[　]})
  let affiliations(en:false)=units.enumerate().map(((i,u))=>{
    let v=all-affiliations.find(a=>a.name==u and has(a.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let contact(en:false)={
    let explicit=m(if en {"correspondence_en"}else{"correspondence"})
    if has(explicit) {explicit}
    else {
      let cs=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if cs.len()==0 and authors.len()==1 {cs=authors.filter(a=>has(a.at("email",default:"")))}
      if cs.len()>0 {cs.map(a=>{
        let name=if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}
        [#name, #a.email]
      }).join("; ")}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let line(c,size:11pt,font:zh-serif,weight:"regular",above:0pt,below:6pt,sticky:false,pos:left)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,size:18pt,font:zh-strong,sticky:true,below:12pt)
  if authors.len()>0 {line(byline(),size:12pt,sticky:true)}
  let title-notes=()
  if signed {
    if units.len()>0 {title-notes.push([作者单位：#affiliations()])}
    if has(contact()) {title-notes.push([通信作者：#contact()])}
    if has(m("funding")) {title-notes.push([基金项目：#m("funding")])}
  }
  if title-notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for item in title-notes {block(item)}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) {line([*摘要：*#s("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {line(m("title_en"),size:15pt,font:latin-serif,weight:"bold",above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(byline(en:true),font:latin-serif,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line(affiliations(en:true),font:latin-serif,size:10.5pt)}
    if signed and has(contact(en:true)) {line([Corresponding author: #contact(en:true)],font:latin-serif,size:10.5pt)}
    if has(s("abstract-en")) {line([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=s("body")
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {
      numbering("一、",k)
    }else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1.",k)}
    else {numbering("（1）",k)}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(s("appendix")) {render-appendix(s("appendix"))}
  for (key,caption) in (("ethics","伦理声明"),("conflict","利益冲突"),("contributions","作者贡献")) {
    if has(m(key)) and (signed or key!="contributions") {line([*#caption：*#m(key)],size:11pt)}
  }
  if signed and has(m("collaborators")) {line([协作组成员：#m("collaborators")],size:11pt)}
  if signed and has(s("acknowledgements")) {line([致谢：#s("acknowledgements")],size:11pt)}
  let refs=s("bibliography")
  if has(refs) {
    line([参考文献],size:12pt,font:zh-strong,pos:center,above:8pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
