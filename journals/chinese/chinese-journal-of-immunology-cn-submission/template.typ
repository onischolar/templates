#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>ok(u.name)).dedup(key:u=>u.name)
  let main=units.first(default:none)
  let main-en=if main!=none{main.at("name_en",default:"")}else{""}
  let other=units.slice(calc.min(1,units.len()))
  let fs=10.3pt
  let lead=6.2pt
  let row(c,size:8.8pt,line-height:13pt,font:zh-serif,weight:"regular",style:"normal",where:left,above:0pt,below:none,sticky:false)=if ok(c){
    block(width:100%,above:above,below:if below==none{line-height - size}else{below},sticky:sticky,align(where,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:line-height - size,spacing:line-height - size,justify:where==left)
      c
    }))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.8pt,top:65pt,bottom:60pt),columns:2,
    numbering:"1",header:align(right,text(font:zh-serif,size:8pt,[中国免疫学杂志])))
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:11.8pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:2):set text(size:10.3pt,font:zh-strong)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.3pt,font:zh-serif,weight:"regular")
  let en-names=authors.filter(a=>ok(a.at("name_en",default:none))).map(a=>a.name_en)
  let notes=if meta.is_blind{()}else{
    let n=(
      if ok(g("funding")){[#strong[基金项目：]#g("funding")]},
      if ok(g("author_bio")){[#strong[作者简介：]#g("author_bio")]},
      if ok(g("corresponding")){[#strong[通信作者：]#g("corresponding")]}else{
        let cs=authors.filter(a=>a.at("corresponding",default:false))
        if cs.len()>0{[#strong[通信作者：]#cs.map(a=>[#a.name#if ok(a.at("email",default:"")){[，#a.email]}]).join("；")]}
      },
      if other.len()>0{[#strong[其他作者单位：]#other.map(u=>{
        let ns=authors.filter(a=>a.affiliation_list.any(x=>x.name==u.name)).map(a=>a.name)
        [#ns.join("、")：#u.name#if ok(u.at("name_en",default:none)){[（#u.name_en）]}]
      }).join("；")]},
      if ok(g("co_contribution")){[#strong[共同贡献：]#g("co_contribution")]},
    )
    n.filter(x=>x!=none)
  }
  set footnote(numbering:n=>numbering("①",calc.max(1,n - int(notes.len()>0))))
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:2pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:7.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front={
    if ok(g("doi")){row([doi：#g("doi")],size:9pt,below:8pt)}
    row(meta.title,size:14.7pt,line-height:21pt,font:zh-strong,weight:"bold",sticky:true,below:8pt)
    if authors.len()>0{
      row(authors.map(a=>a.name).join("　"),size:10.3pt,line-height:16pt,sticky:true)
    }
    if main!=none{row([( #main.name )],size:10.3pt,line-height:16pt,font:zh-fangsong,below:8pt)}
    let codes=(
      if ok(g("classification")){[中图分类号　#g("classification")]},
      if ok(g("document_code")){[文献标志码　#g("document_code")]},
      if ok(g("article_number")){[文章编号　#g("article_number")]},
    ).filter(x=>x!=none)
    if codes.len()>0{row(codes.join("　　"),weight:"bold")}
    if ok(s("abstract")){row([#strong[［摘　要］] #s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[［关键词］] #meta.keywords_list.join("；")])}
    row(g("title_en"),size:13.7pt,line-height:18pt,font:latin-serif,weight:"bold",above:4pt,sticky:true)
    if en-names.len()>0 or ok(main-en){
      row([#text(style:"italic",en-names.join(", "))#if ok(main-en){[. #main-en]}],font:latin-serif,size:10.3pt,line-height:14pt)
    }
    if ok(s("abstract-en")){row([#strong[［Abstract］] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[［Key words］] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  place(top,scope:"parent",float:true,clearance:8pt,front)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  set figure(numbering:"1",gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:8.8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:8.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  s("body")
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
    app
  }
  if not meta.is_blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    row([参考文献：],size:10.3pt,line-height:16pt,font:zh-strong,weight:"bold",above:6pt,sticky:true)
    render-bib(s("bibliography"),size:7.8pt,leading:4.3pt,entry-spacing:4.3pt,hanging-indent:16pt)
  }
  if ok(g("received_date")) or ok(g("revised_date")){
    row([#if ok(g("received_date")){[收稿：#g("received_date")]} #if ok(g("revised_date")){[修回：#g("revised_date")]}],size:7.8pt,where:right)
  }
}
