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
  show:oni-academic-defaults
  show:oni-figures
  let get(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ],())
  let writers=if meta.is_blind{()}else{meta.authors}
  let all=writers.map(a=>a.affiliation_list).flatten()
  let units=all.map(a=>a.name).filter(present).dedup()
  let en-unit(n)=all.find(x=>x.name==n and present(x.at("name_en",default:none)))
  let authors(en:false)=writers.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let u=a.affiliation_list.map(x=>x.name).filter(x=>x in units and (not en or en-unit(x)!=none)).dedup().map(x=>str(units.position(y=>x==y)+1))
    if present(n){[#n#if units.len()>1 and u.len()>0{super(u.join(","))}]}
  }).filter(present).join(if en{", "}else{"　"})
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:writers.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,top:24mm,bottom:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",a:left,sticky:false,space:6pt)=if present(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:.5em,spacing:.5em,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let notes=()
  if not meta.is_blind{
    if present(get("funding")){notes.push([基金项目：#get("funding")])}
    if present(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
  }
  set footnote(numbering:"①")
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-serif,weight:"bold",size:20pt,a:center,sticky:true,space:9pt)
  if notes.len()>0{counter(footnote).update(0)}
  line(authors(),a:right,sticky:true)
  if units.len()>0{line(unit-list(),size:10.5pt,a:right,sticky:true)}
  if present(content("abstract")){line([#text(font:zh-strong,weight:"bold")[内容摘要：]#content("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("　")],size:10.5pt)}
  let head-number(..ns)={
    let n=ns.pos()
    let i=n.last()
    if n.len()==1{numbering("一、",i)}
    else if n.len()==2{numbering("1.",i)}
    else if n.len()==3{numbering("（1）",i)}
    else{numbering("（1）",i)}
  }
  set heading(numbering:head-number,supplement:[节])
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:4):set heading(numbering:none)

  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:4):set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:1):set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:2):set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:4):set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show heading.where(level:3):it=>context{
    h(-2em)
    [#if it.numbering!=none{counter(heading).display(it.numbering);h(.3em)}#it.body。 ]
  }
  oni-run-in-headings(content("body"),levels:(3,))

  if not meta.is_blind and present(content("acknowledgements")){line([#strong[致谢：]#content("acknowledgements")],size:10.5pt)}
  if present(content("appendix")){render-appendix(oni-run-in-headings(content("appendix"),levels:(3,)))}
  if present(content("bib_manual")){
    line([参考文献],font:zh-strong,weight:"bold",sticky:true)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      content("bib_manual")
    }
  }
  line(get("title_en"),font:latin-serif,weight:"bold",size:14pt,a:center,sticky:true,space:9pt)
  line(authors(en:true),font:latin-serif,a:center,sticky:true)
  if units.any(v=>en-unit(v)!=none){line(unit-list(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)}
  if present(content("abstract-en")){line([#strong[Abstract: ]#content("abstract-en")],font:latin-serif,size:10.5pt,sticky:true)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
}
