#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  // The current instructions require Chinese titles and notes for figures and tables.
  show: oni-figures.with(layout:p=>{
    let title=block(width:100%,sticky:p.above,align(center,p.caption))
    let body=if p.kind==image {align(center,p.body)} else {p.body}
    if p.above {
      p.words
      title
      body
    } else {
      body
      title
    }
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  let param(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(e=>e.name).filter(has).dedup()
  let en-unit(unit)={
    let match=entries.find(e=>e.name==unit and has(e.at("name_en",default:none)))
    if match!=none {match.name_en}else{""}
  }
  let person(a,english:false)={
    let name=if english {a.name_en}else{a.name}
    let nums=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }
  let affiliations(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {super(str(i+1))}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  let teaching=param("article_type")=="teaching"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let front(content,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,content)
  })
  front([#meta.title#if named and has(param("funding")) {footnote(numbering:_=>[],[#strong[基金项目：]#param("funding")])}],size:18pt,weight:"bold",where:center,below:10pt)
  if named and has(param("funding")) {counter(footnote).update(0)}
  if authors.len()>0 {front(authors.map(a=>person(a)).join("，"),size:12pt,where:center)}
  if units.len()>0 {front([#affiliations()],size:10.5pt,where:center,below:5pt)}
  if named and has(param("correspondence")) {front([通信作者：#param("correspondence")],size:10.5pt,where:center)}
  if has(get("abstract")) {front([#strong[摘要] #get("abstract")],above:6pt)}
  if meta.keywords_list.len()>0 {front([#strong[关键词] #meta.keywords_list.join("；")])}
  if has(param("clc")) or has(param("document_code")) {
    front([#if has(param("clc")){[#strong[中图分类号] #param("clc")]} #h(1em) #if has(param("document_code")){[#strong[文献标志码] #param("document_code")]}])
  }
  if not teaching and (has(param("title_en")) or has(get("abstract-en")) or meta.keywords_en_list.len()>0) {
    {
      set text(lang:"en",font:latin-serif)
      if has(param("title_en")) {front(param("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10pt,below:6pt)}
      let ea=authors.filter(a=>has(a.at("name_en",default:none)))
      if ea.len()>0 {front(ea.map(a=>person(a,english:true)).join(", "),font:latin-serif,size:11pt,where:center)}
      if units.any(u=>has(en-unit(u))) {front([#affiliations(english:true)],font:latin-serif,size:10pt,where:center,below:5pt)}
      if has(get("abstract-en")) {front([#strong[Abstract] #get("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {front([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif)}
      if named and has(param("funding_en")) {front([#strong[Funded by] #param("funding_en")],font:latin-serif)}
    }
  }
  let body=get("body")
  let first=body.fields().at("children",default:(body,)).find(c=>c.func()==heading and c.at("depth",default:1)==1)
  let has-intro=first!=none and first.body in ([前言],[引言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if has-intro {
      if n.len()==1 and n.first()==1 {return []}
      n.at(0) -= 1
    }
    numbering("1.1.1",..n)
  },supplement:[节])
  show heading:set block(sticky:true,above:7pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  body
  if has(param("ethics")) {front([#strong[伦理审批：]#param("ethics")])}
  if named and has(get("acknowledgements")) {
    front([#strong[志谢] #get("acknowledgements")],above:6pt)
  }
  if named and has(param("contribution")) {front([#strong[作者贡献：]#param("contribution")])}
  if named and has(param("conflict")) {front([#strong[利益冲突：]#param("conflict")])}
  if has(get("bibliography")) or has(get("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(get("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)
  }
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
  if has(get("appendix")) {render-appendix(get("appendix"), bare:{heading(numbering:none)[附录]})}
}
