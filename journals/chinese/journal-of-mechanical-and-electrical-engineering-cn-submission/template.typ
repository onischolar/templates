#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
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
  let nonempty(v)=v not in (none,"",[],[ ])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let org=aff.map(a=>a.name).filter(nonempty).dedup()
  let name-row(a,en:false)={
    let en-name=a.at("name_en",default:"")
    let name=if en and nonempty(en-name){en-name}else{a.name}
    let indexes=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in org).dedup().map(x=>str(org.position(u=>u==x)+1))
    [#name#if org.len()>1 and indexes.len()>0{super(indexes.join(","))}#if a.at("corresponding",default:false){super[\*]}]
  }
  let affiliation-row(en:false)={
    let entries=()
    for (i,o) in org.enumerate(){
      let translated=aff.find(a=>a.name==o and nonempty(a.at("name_en",default:"")))
      let name=if en{if translated!=none{translated.name_en}else{none}}else{o}
      if nonempty(name){entries.push(if org.len()>1{[#(i+1). #name]}else{name})}
    }
    entries
  }
  // A4 dimensions, 1418/1531 twip margins, 36 pt column gap, 327 twip line grid
  // from the editor's posted revised manuscript. Only the drafting page rule is printed.
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,y:76.55pt),columns:1,numbering:none,number-align:center+bottom,header:line(length:100%,stroke:.45pt))
  set columns(gutter:36pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.85pt,spacing:5.85pt,justify:true)
  let info(size:10pt,font:zh-serif,pitch:18.4pt,side:left,bold:false,after:0pt,sticky:false,c)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:calc.max(0pt,pitch - size),spacing:calc.max(0pt,pitch - size),justify:side==left)
    align(side,c)
  })
  let note-lines=()
  if named {
    for (key,label) in (("received_date","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通信联系人")){
      if nonempty(m(key)){note-lines.push([#strong[#label：]#m(key)])}
    }
  }
  let note-body=note-lines.join(linebreak())
  let has-note=note-lines.len()>0
  let note-number(n)=str(calc.max(1,n - if has-note{1}else{0}))
  set footnote(numbering:note-number)
  set footnote.entry(separator:line(length:37%,stroke:.45pt),clearance:8pt,indent:0pt,gap:2pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let front=block(width:100%,{
    info(size:18pt,pitch:36pt,side:center,bold:true,after:18pt,sticky:true,[#meta.title#if named and nonempty(m("funding")){super[\*]}])
    if authors.len()>0{
      info(size:10pt,side:center,authors.map(a=>name-row(a)).join("，"))
    }
    let cn=affiliation-row()
    if cn.len()>0{info(size:10pt,side:center,[（#cn.join("；")）])}
    if nonempty(s("abstract")){info([#strong[摘要：]#s("abstract")])}
    if meta.keywords_list.len()>0{info([#strong[关键词：]#meta.keywords_list.join("；")])}
    let codes=()
    for (key,label) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")){
      if nonempty(m(key)){codes.push([#strong[#label：]#m(key)])}
    }
    if codes.len()>0{info(codes.join(h(2em)))}
    if nonempty(m("title_en")){
      info(size:16pt,font:latin-serif,pitch:18.4pt,side:center,bold:true,after:4pt,sticky:true,m("title_en"))
      if authors.len()>0{
        info(size:10.5pt,font:latin-serif,pitch:13pt,side:center,authors.map(a=>name-row(a,en:true)).join(", "))
      }
      let en=affiliation-row(en:true)
      if en.len()>0{
        info(size:10.5pt,font:latin-serif,pitch:13pt,side:center,[(#en.join("; "))])
      }
    }
    if nonempty(s("abstract-en")){info(font:latin-serif,pitch:11.6pt,[#strong[Abstract: ]#s("abstract-en")])}
    if meta.keywords_en_list.len()>0{info(font:latin-serif,pitch:11.6pt,[#strong[Key words: ]#meta.keywords_en_list.join("; ")])}
  })

  set heading(numbering:(..nums)=>{
    let vals=nums.pos()
    vals.at(0)=vals.first()-1
    numbering("1.1.1",..vals)
  })
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:16pt)
  show heading:set par(first-line-indent:0pt,leading:5.85pt,spacing:5.85pt,justify:false)
  show heading:set block(above:6pt,below:5.85pt,sticky:true)

  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))

  let body={
    s("body")
    if nonempty(s("appendix")){
      render-appendix(s("appendix"))
    }
    if named and nonempty(s("acknowledgements")){
      heading(numbering:none)[致谢]
      s("acknowledgements")
    }
    if nonempty(s("bibliography")){
      heading(numbering:none)[参考文献(References):]
      render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)
    }
    // The official specimen ends with correspondence details separately.
    if named and nonempty(m("contact")){
      pagebreak(weak:true)
      set page(columns:1)
      info(size:16pt,pitch:22pt,side:center,bold:true,after:20pt,[作者通信联系信息表])
      info(size:12pt,pitch:18pt,[#m("contact")])
    }
  }
  // The editor's current DOC has a nextPage section break after the English
  // keywords. Its front section uses 1134 twips and no printed folio;
  // the body starts the following page, in two columns, with 1418 twip margins.
  if has-note{footnote(numbering:_=>[],note-body)}
  front
  if nonempty(s("body")) or nonempty(s("bibliography")) or nonempty(s("appendix")) or (named and (nonempty(m("contact")) or nonempty(s("acknowledgements")))){
    pagebreak(weak:true)
    set page(columns:2,margin:(x:70.9pt,y:76.55pt),numbering:"1")
    body
  }
}
