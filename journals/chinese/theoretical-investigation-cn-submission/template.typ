#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let names=authors.map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }).join([　])
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,fs:11pt,face:zh-serif,where:left,weight:"regular",gap:4pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:where==left)
      align(where,c)
    })
  }
  row(meta.title,fs:20pt,face:zh-strong,where:center,weight:"bold",gap:8pt,sticky:true)
  if has(get("subtitle")){row([——#get("subtitle")],fs:15pt,where:center,sticky:true)}
  if has(names){row(names,fs:14pt,where:center,sticky:units.len()>0)}
  for (i,u) in units.enumerate(){
    row([#if units.len()>1{[#(i+1). ]}#u.name],fs:11pt,where:center,gap:1pt)
  }
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],gap:5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],gap:5pt)}
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    if ns.len()==1{numbering("一、",ns.last())}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){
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
  }
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:8pt,below:5pt,sticky:true,text(font:zh-strong,size:12pt)[参考文献：])
    render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:1.5em)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    row(get("title_en"),fs:14pt,face:latin-serif,where:center,weight:"bold",sticky:true)
    row(authors.map(a=>a.at("name_en",default:"")).filter(has).join(", "),face:latin-serif,where:center)
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
  if not meta.is_blind{
    for (k,l) in (("funding","基金项目"),("author_profile","作者简介"),("contact_address","联系信息")){
      if has(get(k)){row([#strong[#l：]#get(k)])}
    }
    for a in authors.filter(a=>has(a.at("email",default:""))){row([#a.name　电子邮箱：#a.email])}
  }
}
