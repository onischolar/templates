#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let names(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:none)).filter(has).join([　])
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:30mm),header:context {
    if counter(page).get().first()==1{
      set text(font:zh-serif,size:10.5pt)
      [《产经评论》　#get("issue")]
      line(length:100%,stroke:.45pt)
    }
  },footer:context{
    if counter(page).get().first()>1{align(right,counter(page).display("1"))}
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:3pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  if has(get("column_name")){line([【#get("column_name")】],font:zh-strong,bold:true)}
  line(meta.title,size:22pt,font:zh-serif,a:center,space:7pt,sticky:true)
  line(names(),size:10.5pt,font:zh-strong,a:center,sticky:true)
  if has(slot("abstract")){line([#text(font:zh-strong)[［摘要］]#slot("abstract")],font:zh-fangsong)}
  if meta.keywords_list.len()>0{line([#text(font:zh-strong)[［关键词］]#meta.keywords_list.join("；")],font:zh-fangsong)}
  let ids=(
    if has(get("clc")){[［中图分类号］#get("clc")]},
    if has(get("document_code")){[［文献标识码］#get("document_code")]},
    if has(get("article_number")){[［文章编号］#get("article_number")]}
  ).filter(has)
  line(ids.join([　]),font:zh-fangsong)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let notes=()
  if not meta.is_blind {
    if has(get("received")){notes.push([［收稿日期］#get("received")])}
    if has(get("funding")){notes.push([［基金项目］#get("funding")])}
    if has(get("author_bio")){notes.push([［作者简介］#get("author_bio")])}
    if units.len()>0{notes.push([［作者单位］#units.join("；")])}
    if has(get("correspondence")){notes.push([［通讯作者］#get("correspondence")])}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一",n.last())+[　]}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading.where(level:1):set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:2):set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#it.body
    #h(.4em)
  ]
  show heading.where(level:4):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#it.body
    #h(.4em)
  ]
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt),stroke:(top:.5pt,bottom:.5pt,left:.5pt,right:none))
  show table.cell.where(x:0):set table.cell(stroke:(left:none))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  oni-run-in-headings(slot("body"),levels:(3,4))
  if not meta.is_blind and has(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    line([【参考文献】],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
    let manual=slot("bib_manual")
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2.1pt)
  }
  line(get("title_en"),font:latin-serif,size:10.5pt,bold:true,a:center,space:7pt,sticky:true)
  line(names(en:true),font:latin-serif,a:center,sticky:true)
  if has(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{line([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
