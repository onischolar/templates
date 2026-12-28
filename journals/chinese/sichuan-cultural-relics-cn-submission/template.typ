#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E9%98%BF%E6%8B%89%E4%BC%AF%E4%B8%96%E7%95%8C%E7%A0%94%E7%A9%B6/%E9%98%BF%E6%8B%89%E4%BC%AF%E4%B8%96%E7%95%8C%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false,above:6pt,below:6pt)=if has(c){
    block(width:100%,sticky:sticky,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>context{
    let fund=query(<scww-funding>).at(0,default:none)
    if fund!=none and e.note.location()==fund.location(){e}
  }
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let funding=not meta.is_blind and has(p("funding"))
  row([#meta.title#if funding{[#footnote(numbering:_=>"*",[基金项目：#p("funding")]) <scww-funding>]}],size:15pt,font:zh-strong,bold:true,a:center,sticky:true)
  if authors.len()>0{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      row([#a.name#if units.len()>0{h(.5em);[（#units.join("；")）]}],a:center,above:2pt,below:2pt,sticky:true)
    }
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set align(center)
  let digits=("○","一","二","三","四","五","六","七","八","九")
  let chinese-number(n)=str(n).clusters().map(c=>digits.at(int(c))).join()
  set figure(numbering:chinese-number,gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  let marker(n)=[［#n］]
  let note-label(n)=label("scww-endnote-"+str(n))
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  {
    if funding{counter(footnote).update(0)}
    show link:it=>if not other-style and (it.dest in targets) {it.body}else{it}
    set footnote(numbering:marker)
    show footnote:f=>context{
      let n=counter(footnote).at(f.location()).first()
      super(link(note-label(n),marker(n)))
    }
    if has(s("body")){s("body")}
    if has(s("appendix")){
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
      app
    }
    if not meta.is_blind and has(s("acknowledgements")){row([附记：#s("acknowledgements")])}
  }
  if not meta.is_blind{
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("contact")){row([联系方式：#p("contact")])}
  }
  context{
    let fund=query(<scww-funding>).at(0,default:none)
    let notes=query(footnote).filter(f=>fund==none or fund.location()!=f.location())
    if notes.len()>0{
      row([注释：],font:zh-strong,bold:true,sticky:true)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,breakable:true,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#marker(n)#note-label(n) #f.body]
        })
      }
    }
  }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();render-bib(bibliography,size:10.5pt,leading:5pt,hanging-indent:2em)}
}
