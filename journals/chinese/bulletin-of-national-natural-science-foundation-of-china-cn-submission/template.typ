#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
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
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super(if en {"*"}else{"**"})}]
  }).join(if en {"  "}else{"　　"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19.05mm,top:17.5mm,bottom:20mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:7.6pt,justify:true)
  set footnote.entry(separator:line(length:25%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:size*.725,spacing:size*.725,justify:where==left)
    align(where,c)
  })
  let dates=()
  if signed and has(m("received_date")) {dates.push([收稿日期：#m("received_date")])}
  if signed and has(m("revised_date")) {dates.push([修回日期：#m("revised_date")])}
  let correspondence=if has(m("correspondence")) {m("correspondence")}else{authors.filter(a=>a.at("corresponding",default:false)).map(a=>[ #a.name #a.at("email",default:"") ]).join([；])}
  let notes=if signed {
    (
      if dates.len()>0 {dates.join([；])},
      if has(m("title_note")) {[\* #m("title_note")]},
      if has(m("equal_contribution")) {[† #m("equal_contribution")]},
      if has(correspondence) {[\*\* 通信作者：#correspondence]},
      if has(m("funding")) {[本文受到#m("funding")资助。]},
    ).filter(has)
  }else{()}
  row([#meta.title#if signed and has(m("title_note")) {super("*")}#if notes.len()>0 {footnote(numbering:_=>[],text(font:zh-fangsong,notes.join(linebreak())))}],size:14pt,weight:"bold",where:center,sticky:true,below:10.5pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(people(),font:zh-kai,where:center,sticky:true,below:5.25pt)}
  for (i,u) in units.enumerate() {
    row([#(i+1). #u],font:zh-fangsong,where:center,below:3pt)
  }
  if has(s("abstract")) {row([#strong[[摘　要]]　#s("abstract")],above:5.25pt)}
  if meta.keywords_list.len()>0 {row([#strong[[关键词]]　#meta.keywords_list.join("；")],below:5.25pt)}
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
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]) {[]}else{it}
  show heading:set text(font:zh-serif,weight:"bold",size:10.5pt)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading.where(level:4):set text(font:zh-kai,weight:"regular")
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:7.6pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt,justify:false)
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  if has(body) {body}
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
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{row([附录],weight:"bold",above:5.25pt,below:5.25pt,sticky:true)})}
  if signed and has(s("acknowledgements")) {row([#strong[致谢]　#s("acknowledgements")],above:5.25pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参 考 文 献],size:12pt,weight:"bold",where:center,above:7pt,below:5.25pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:6.5pt,entry-spacing:6.5pt)
  }
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10.5pt,below:5.25pt,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),font:latin-serif,where:center,sticky:true,below:5.25pt)}
  if (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) { for (i,u) in units.enumerate() {row([#(i+1). #en-unit(u)],font:latin-serif,style:"italic",where:center,below:3pt)} }
  if has(s("abstract-en")) {row([#strong[Abstract]　#s("abstract-en")],font:latin-serif,above:5.25pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords]　#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if signed and has(m("author_bio")) {row(m("author_bio"),above:10.5pt)}
  if signed and has(m("corresponding_bio")) {row(m("corresponding_bio"),above:5.25pt)}
}
