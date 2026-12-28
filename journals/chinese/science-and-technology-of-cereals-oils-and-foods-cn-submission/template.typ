#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(none,"续表","续表"),repeat-caption:true,mark-first:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:8pt,top-edge:8pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4.5pt,justify:false)
      set align(center)
      show block:set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;cap;align(center,p.body)}else{align(center,p.body);cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let is-contact(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}#if is-contact(a){super("*")}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join([#linebreak()])
  let frame=(paper:"a4",margin:(left:56.7pt,right:54.6pt,top:70pt,bottom:52pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.14pt,spacing:7.14pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front={
    row(meta.title,fs:27pt,face:zh-serif,weight:"bold",where:center,gap:12pt,pitch:31.6pt)
    if has(names()){row(names(),fs:12pt,face:zh-kai,where:center,gap:6pt,pitch:16pt)}
    if has(address()){row([（#address()）],fs:10pt,face:zh-kai,where:center,pitch:16.2pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:10pt,face:zh-kai,pitch:17.6pt,inset:21pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10pt,face:zh-kai,pitch:17.6pt,inset:21pt)}
    if has(get("classification")) or has(get("document_code")){
      row([
        #if has(get("classification")){[#text(font:zh-strong)[中图分类号：]#get("classification")　]}
        #if has(get("document_code")){[#text(font:zh-strong)[文献标志码：]#get("document_code")]}
      ],fs:10pt,pitch:17.6pt,inset:21pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,where:center,gap:7pt,pitch:15.2pt,weight:"bold")}
    if has(names(en:true)){row(names(en:true),fs:10pt,face:latin-serif,where:center,pitch:14pt)}
    if has(address(en:true)){row([(#address(en:true))],fs:10pt,face:latin-serif,where:center,pitch:14.1pt)}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],fs:10pt,face:latin-serif,pitch:16.5pt,inset:21pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif,pitch:16.5pt,inset:21pt)}
  }
  let notes=()
  if not meta.is_blind{
    let dates=(("received","收稿日期"),("revised","修回日期"),("accepted","录用日期")).filter(((k,_))=>has(get(k))).map(((k,l))=>[#strong[#l：]#get(k)])
    if dates.len()>0{notes.push(dates.join([　]))}
    for (k,l) in (("funding","基金项目"),("funding_en","Supported by"),("first_author","第一作者"),("corresponding","通信作者")){
      if has(get(k)){notes.push([#strong[#l：]#get(k)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  let note-body=if notes.len()>0{
    line(length:28%,stroke:.5pt)
    for n in notes{row(n,fs:7.5pt,pitch:11.5pt,gap:1pt)}
  }
  context{
    let w=483.98pt
    if measure(front,width:w).height+measure(note-body,width:w).height > 610pt{
      set page(..frame,columns:1)
      if notes.len()>0 and measure(note-body,width:w).height < 170pt{
        place(bottom,float:true,clearance:9pt,note-body)
        front
      }else{front;note-body}
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:9pt,note-body)}
    }
  }
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading.where(level:2):set text(size:10.5pt,top-edge:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:7.14pt,below:7.14pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt,pitch:17.64pt)}
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:9pt,below:4pt,sticky:true,text(font:zh-strong,size:12pt)[参考文献：])
    render-bib(slot("bibliography"),size:8pt,leading:5pt,hanging-indent:1.5em)
  }
}
