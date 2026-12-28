#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(present).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and numbers.len()>0 {super(numbers.join(","))}]
  }).join(if en {", "}else{[　]})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(v=>v.name==u and present(v.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let corresponding=authors.filter(a=>a.at("corresponding",default:false))
  let contacts=authors.filter(a=>present(a.at("email",default:"")))
  let correspondence(en:false)={
    let explicit=field(if en {"correspondence_en"}else{"correspondence"})
    if present(explicit) {explicit}
    else if authors.len()==1 and contacts.len()>0 {contacts.first().email}
    else if corresponding.len()>0 {
      let a=corresponding.first()
      let name=if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}
      let address=a.affiliation_list.map(u=>if en and present(u.at("name_en",default:"")) {u.name_en}else{u.name}).filter(present).join(if en {"; "}else{"；"})
      [#name#if present(address) {if en {", "}else{"，"};address}#if present(a.at("email",default:"")) {[, Email: #a.email]}]
    }else {none}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:11pt,font:zh-serif,weight:"regular",above:0pt,below:6pt,sticky:false,pos:left)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,font:zh-strong,size:18pt,weight:"bold",below:9pt,sticky:true)
  if authors.len()>0 {line(byline(),size:12pt,sticky:true)}
  if units.len()>0 {line(addresses(),size:10.5pt)}
  if signed and present(correspondence()) {
    line([#if authors.len()==1 [Email：]else[通信作者：]#correspondence()],size:10.5pt)
  }
  if present(slot("abstract")) {line([*【摘要】* #slot("abstract")])}
  if meta.keywords_list.len()>0 {line([*【关键词】* #meta.keywords_list.join("；")])}
  if signed and present(field("funding")) {line([*基金项目：*#field("funding")],size:10.5pt)}
  if present(field("trial_registration")) {line([*临床试验注册：*#field("trial_registration")])}
  if present(field("guideline_registration")) {line([*实践指南注册：*#field("guideline_registration")])}
  let english=present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or present(field("guideline_registration_en")) or present(field("trial_registration_en")) or (signed and present(field("funding_en")))
  if english {
    if present(field("title_en")) {line(field("title_en"),font:latin-serif,size:14pt,weight:"bold",above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(byline(en:true),font:latin-serif,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line(addresses(en:true),font:latin-serif,size:10.5pt)}
    if signed and present(correspondence(en:true)) {
      line([#if authors.len()==1 [Email: ]else[Corresponding author: ]#correspondence(en:true)],font:latin-serif,size:10.5pt)
    }
    if present(slot("abstract-en")) {line([*［Abstract］* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*［Key words］* #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if signed and present(field("funding_en")) {line([*Fund program: *#field("funding_en")],font:latin-serif,size:10.5pt)}
    if present(field("trial_registration_en")) {line([*Trial registration: *#field("trial_registration_en")],font:latin-serif)}
    if present(field("guideline_registration_en")) {line([*Practice guideline registration: *#field("guideline_registration_en")],font:latin-serif)}
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {if intro and k==1 {[]}else{numbering("一、",if intro{k - 1}else{k})}}
    else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1.",k)}
    else {numbering("（1）",k)}
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  body
  if present(slot("appendix")) { context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  if present(field("ethics")) {line([*伦理声明：*#field("ethics")],above:7pt)}
  if present(field("conflict")) {line([*利益冲突：*#field("conflict")])}
  if signed and present(field("contributions")) {line([*作者贡献声明：*#field("contributions")])}
  if signed and present(slot("acknowledgements")) {line([志谢：#slot("acknowledgements")])}
  let refs=slot("bibliography")
  if present(refs) {
    line([参考文献],font:zh-strong,weight:"bold",size:12pt,above:8pt,sticky:true,pos:center)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if present(slot("tables")) {slot("tables")}
  if present(slot("figures")) {slot("figures")}
}
