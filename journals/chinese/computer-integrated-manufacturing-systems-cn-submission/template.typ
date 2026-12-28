#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  show: oni-figures.with(layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
      set par(first-line-indent:0pt,leading:8pt,justify:false)
      set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(font:zh-serif,size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let indices(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let is-contact(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if indices(a,en:en).len()>0{super(indices(a,en:en).join(","))}#if is-contact(a){super("*")}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let row(c,fs:10.5pt,face:zh-serif,where:left,gap:3pt,pitch:23.4pt,indent:0pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    let dates=(("received","收稿日期","Received"),("revised","修订日期","Revised")).filter(((k,_,_))=>has(get(k)))
    if dates.len()>0{
      notes.push(dates.map(((k,l,_))=>[#strong[#l：]#get(k)]).join([；]))
    }
    if has(get("funding")){notes.push([#strong[基金项目：]#get("funding")])}
    if has(get("author_profile")){notes.push([#strong[作者简介：]#get("author_profile")])}
    if has(get("corresponding")){
      notes.push([#strong("*通信作者：")#get("corresponding")])
    }
    let contacts=authors.filter(a=>is-contact(a) and has(a.at("email",default:"")))
    for a in contacts{
      notes.push([#a.name　E-mail: #a.email])
    }
    for a in authors.filter(a=>not is-contact(a)){
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  let foot(c,english:false)=if c.len()>0{
    line(length:40%,stroke:.5pt)
    for n in c{row(n,fs:9pt,face:if english{latin-serif}else{zh-serif},pitch:16.5pt,gap:1pt)}
  }
  let foot-cn=foot(notes)
  if notes.len()>0{
    context{
      if measure(foot-cn,width:425.2pt).height < 160pt{place(bottom,float:true,clearance:8pt,foot-cn)}
      else{foot-cn}
    }
  }
  row(meta.title,fs:18pt,face:zh-serif,weight:"bold",where:center,pitch:27pt,gap:8pt,sticky:true)
  if has(names()){row([#names() #if has(address()){[（#address()）]}],fs:10.5pt,where:center,pitch:23.4pt,gap:6pt)}
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("classification")) or has(get("document_code")){
    row([
      #if has(get("classification")){[#strong[中图分类号：]#get("classification")　]}
      #if has(get("document_code")){[#strong[文献标识码：]#get("document_code")]}
    ])
  }
  set footnote.entry(separator:line(length:40%,stroke:.5pt),clearance:6pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12.9pt,justify:false)
  show heading:set block(above:12.9pt,below:12.9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],pitch:23.4pt,indent:2em)}
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:10pt,below:8pt,sticky:true,align(left,text(font:zh-strong,size:10.5pt)[参考文献：]))
    {
      set par(justify:false)
      render-bib(slot("bibliography"),size:10.5pt,leading:12.9pt,hanging-indent:2em)
    }
  }
  if has(get("title_en")) or has(slot("abstract-en")) or has(names(en:true)) or meta.keywords_en_list.len()>0 or (not meta.is_blind and has(get("funding_en"))){
    if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center,gap:7pt,pitch:24pt,sticky:true)}
    if has(names(en:true)){row([#names(en:true) #if has(address(en:true)){[(#address(en:true))]}],face:latin-serif,where:center,pitch:23.4pt,sticky:true)}
    if has(slot("abstract-en")){
      let a=[#strong[Abstract: ]#slot("abstract-en")]
      context{
        let natural=row(a,face:latin-serif,indent:2em,pitch:23.4pt)
        let short=measure(natural,width:425.2pt).height < 180pt
        row(a,face:latin-serif,indent:2em,pitch:23.4pt,sticky:short and meta.keywords_en_list.len()>0)
      }
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,indent:2em,pitch:23.4pt)}
    if not meta.is_blind and has(get("funding_en")){
      let f=foot(([#strong[Foundation items: ]#get("funding_en")],),english:true)
      context{if measure(f,width:425.2pt).height < 100pt{place(bottom,float:true,clearance:8pt,f)}else{f}}
    }
  }
}
