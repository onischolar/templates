#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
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
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let rule=line
  set page(paper:"a4",margin:(x:56.7pt,top:60pt,bottom:50pt),columns:2,header:context {
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if counter(page).get().first()==1{
      align(center,[中国惯性技术学报#linebreak()#text(font:latin-serif)[Journal of Chinese Inertial Technology]])
    } else {
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),[],[中国惯性技术学报],counter(page).display("1"))
    }
    rule(length:100%,stroke:0.6pt)
  })
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    if filled(field("article_number")){line([文章编号：#field("article_number")],size:9pt)}
    line(meta.title,size:15pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),size:12pt,font:zh-fangsong,a:center,sticky:true)
    if units.len()>0 {line([（#addresses()）],font:zh-serif,size:10pt,a:center,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],font:zh-serif,size:10pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-serif,size:10pt)}
    if filled(field("clc")) or filled(field("document_code")){line([#if filled(field("clc")){[中图分类号：#field("clc")]}　#if filled(field("document_code")){[文献标志码：#field("document_code")]}],size:10.5pt)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:15pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line([( #addresses(en:true) )],font:latin-serif,size:9pt,a:center,sticky:true)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("received")){notes.push([收稿日期：#field("received")])}
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("author_bio")){notes.push([作者简介：#field("author_bio")])}
    if filled(field("correspondence")){notes.push([通信作者：#field("correspondence")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  if filled(slot("body")){
    context {
      if oni-exceeds-page(front,columns:1){
        page(columns:1)[#first-notes()#front]
      }else{
        place(top,scope:"parent",float:true,front)
        first-notes()
      }
    }
  }else{
    set page(columns:1)
    first-notes()
    front
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell.where(y:0):set table.cell(stroke:(top:1.5pt,bottom:.5pt))
  show table: it=>align(center,block(breakable:true,stroke:(bottom:1.5pt),it))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){render-appendix(slot("appendix"))}
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献（References）：],font:zh-strong,size:9pt,bold:true,a:left,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2pt)
  }
}
