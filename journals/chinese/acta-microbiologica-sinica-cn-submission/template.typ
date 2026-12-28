#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults.with(table-align:left)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(english:false)=authors.filter(a => not english or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(u=>u==n)+1))
    [#if english and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ids.len()>0 {super(ids.join(","))}#if a.at("equal_contribution",default:false) {super("#")}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if english {", "}else{"，"})
  let orgs(english:false)=units.enumerate().map(((i,u))=>[
    #(i+1) #if english {en-unit(u)}else{u}
  ]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The editor's Word forms use a custom paper and explicitly instruct
  // five-point Song text, single spacing, with no added bold body text.
  set page(width:8.5in,height:28.6cm,margin:(x:2.3cm,top:3.5cm,bottom:2.7cm),numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),number-align:right,number-margin:left,number-clearance:10pt,numbering-scope:"document")
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(left,c)
  })
  // These items are placed before the Chinese title in both official manuscript files.
  if signed {
    if has(m("funding")) {row([资助项目：#m("funding")])}
    if has(m("funding_en")) {row([This work was supported by the #m("funding_en")],font:latin-serif)}
    if authors.any(a=>a.at("equal_contribution",default:false)) {row([\#These authors contributed equally to this work.],font:latin-serif)}
    if has(m("corresponding_info")) {row([\*Corresponding author. E-mail: #m("corresponding_info")],font:latin-serif)}
    if has(m("orcid")) {row([ORCID: #m("orcid")],font:latin-serif)}
    let dates=()
    for (k,label) in (("received_date","Received"),("accepted_date","Accepted"),("published_online","Published online")) {
      if has(m(k)) {dates.push([#label: #m(k)])}
    }
    if dates.len()>0 {row(dates.join("; "),font:latin-serif,below:8pt)}
  }
  row(meta.title,size:22pt,font:zh-sans,sticky:true,above:8pt,below:5pt)
  if authors.len()>0 {row(people(),sticky:true)}
  if units.len()>0 {row(orgs(),below:5pt)}
  if has(s("abstract")) {row([摘 要：#s("abstract")])}
  if meta.keywords_list.len()>0 {row([关键词：#meta.keywords_list.join("；")],below:7pt)}
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:18pt,sticky:true,above:7pt,below:5pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(english:true),font:latin-serif,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(orgs(english:true),font:latin-serif)}
    if has(s("abstract-en")) {row([Abstract: #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([Keywords: #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]){[]}else{it}
  show heading:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set align(left)
  show figure.where(kind:table):set align(left)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(left)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:latin-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if signed and has(s("acknowledgements")) {row([致谢],font:zh-sans,above:6pt,sticky:true);s("acknowledgements")}
  if signed and has(m("contributions")) {row([作者贡献声明],font:zh-sans,above:6pt,sticky:true);m("contributions")}
  if signed and has(m("conflict")) {row([作者利益冲突公开声明],font:zh-sans,above:6pt,sticky:true);m("conflict")}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],font:zh-sans,sticky:true,above:6pt,below:4pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
