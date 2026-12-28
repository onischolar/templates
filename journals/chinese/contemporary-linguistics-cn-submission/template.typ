#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(), "")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:17mm,bottom:90mm,left:42mm,right:42mm),
    numbering:"1",number-align:center+bottom,footer-descent:55pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:1.6pt,spacing:1.6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,pos:left,bold:false,above:4pt,below:4pt,sticky:false)=block(
    width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1.6pt,size*.15),spacing:1.6pt,justify:pos==left)
      align(pos,c)
    })
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt,separator:line(length:31mm,stroke:.4pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
  row([#meta.title#if not meta.is_blind and has(g("funding")){
    footnote(numbering:_=>"*",g("funding"));counter(footnote).update(0)
  }],size:16pt,font:zh-strong,bold:true,pos:center,above:8pt,below:8pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:12pt,pos:center,below:7pt)}
  if has(s("abstract")){row([#strong[提要]#h(1em)#s("abstract")])}
  if meta.keywords_list.len()>0{
    row([#strong[关键词]#h(1em)#meta.keywords_list.join("　")],below:7pt)
  }
  if has(g("title_en")){row(g("title_en"),size:14pt,font:latin-serif,pos:center,bold:true,sticky:true)}
  let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
  if en.len()>0{row(en.join(" and "),font:latin-serif,pos:center)}
  if has(s("abstract-en")){row([#strong[Abstract]#h(1em)#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Keywords]#h(1em)#meta.keywords_en_list.join(", ")],font:latin-serif,below:8pt)
  }
  let hn(..xs)=if xs.pos().len()==1{[#xs.pos().first().]}else{xs.pos().map(str).join(".")}
  set heading(numbering:hn)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:4pt)
  show heading:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt,justify:false)
  show heading.where(level:2):set text(font:zh-serif,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([引用文献],font:zh-strong,bold:true,above:7pt,below:4pt,sticky:true)
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if entries.len()>0 and corrections.len()>0{
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{e.insert("body",text(c.last()))}
        e
      })
      render-bib(s("bib_manual"),size:9pt,leading:2pt,hanging-indent:18pt)
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      oni-bib-default(mode:"hanging",entries:revised,leading:2pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:2pt,hanging-indent:18pt)}
  }
  if has(s("appendix")){render-appendix(s("appendix"))}
  if authors.len()>0{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let mail=a.at("email",default:"")
      if units.len()>0 or has(mail){
        row([#a.name #h(.5em)#units.join("；")#if has(mail){[#h(.5em)#mail]}],size:9pt)
      }
    }
  }
}
