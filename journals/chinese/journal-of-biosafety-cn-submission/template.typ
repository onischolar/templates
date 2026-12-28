#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let en-unit(u)=all.find(a=>a.name==u and ok(a.at("name_en",default:none)))
  let author-list(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let i=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if ok(n){[#n#if units.len()>1 and i.len()>0{super(i.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(ok).join(if en{", "}else{"， "})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{super(str(i+1))}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"； "})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:85.05pt,y:56.7pt),numbering:"1",number-align:right+bottom,footer:context{if counter(page).get().first()>1{align(right,counter(page).display())}})
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:9.5pt,spacing:9.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  let line(c,size:9pt,font:zh-serif,weight:"regular",a:left,sticky:false,pitch:15.6pt,space:4pt)=if ok(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:calc.max(3pt,pitch - size),justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind{
    if ok(p("received")) or ok(p("accepted")){notes.push([#if ok(p("received")){[收稿日期：#p("received")]}#if ok(p("accepted")){if ok(p("received")){h(2em)};[接受日期：#p("accepted")]}])}
    if ok(p("funding")){notes.push([基金项目：#p("funding")])}
    if ok(p("author_bio")){notes.push([第一作者：#p("author_bio")])}
    if ok(p("correspondence")){notes.push([\*通信作者：#p("correspondence")])}
  }
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-strong,size:22pt,weight:"bold",a:center,sticky:true,pitch:33pt,space:12pt)
  if notes.len()>0{counter(footnote).update(0)}
  line(author-list(),size:10.5pt,a:center,sticky:true)
  if units.len()>0{line(addresses(),font:zh-kai,a:center,sticky:true)}
  if ok(s("abstract")){line([#strong[摘要：]#s("abstract")],space:8pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("； ")])}
  line(p("title_en"),font:latin-serif,size:12pt,weight:"bold",a:center,sticky:true,space:10pt)
  line(author-list(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if units.any(u=>en-unit(u)!=none){line(addresses(en:true),font:latin-serif,a:center,sticky:true)}
  if ok(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,space:8pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1",supplement:[节])
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading.where(level:1):set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.body in ([引言],[前言],[绪论]){
      counter(heading).update(0)
      block(width:100%,sticky:true,above:10pt,below:10pt,it.body)
    }else{it}
  }
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  show heading.where(level:2):set block(sticky:true,above:0pt,below:0pt)
  show heading.where(level:3):it=>context{
    h(-2em)
    text(font:zh-kai,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
    h(1em)
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(font:zh-kai,weight:"regular")
  show heading.where(level:4):set block(sticky:true,above:0pt,below:0pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if ok(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  if not meta.is_blind and ok(s("acknowledgements")){line([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
    oni-run-in-headings(app,levels:(3,))
  }
  if ok(s("bibliography")) or ok(s("bib_manual")){
    line([参考文献],font:zh-serif,size:12pt,weight:"bold",a:center,sticky:true,pitch:20pt)
    {
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
      let manual=s("bib_manual")
      if manual!=none{manual}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6.6pt)
      }else{
        let entries=slots.bib_entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.order))
        oni-bib-default(mode:"hanging",entries:entries,leading:6.6pt)
      }
    }
  }
}
