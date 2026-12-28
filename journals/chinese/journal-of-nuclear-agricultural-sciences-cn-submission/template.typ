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
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:9pt,top-edge:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      set align(center)
      show block:set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    let note=if p.note!=none{block(width:100%,above:2pt,align(if p.above{left}else{center},text(font:zh-serif,size:7.5pt,p.note)))}
    if p.above{p.words;cap;p.body;note}else{p.body;note;cap}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let corr(a)=str(authors.position(x=>x==a)+1) in (str(get("corresponding_index")),str(get("corresponding_second_index")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}#if corr(a){super("*")}]}
  }).filter(has).join([　])
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1) #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,fs:10.5pt,face:zh-serif,where:left,pitch:15.7pt,gap:2pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    for (k,l) in (("funding","基金项目"),("author_profile","作者简介"),("corresponding","*通讯作者"),("corresponding_second","共同通讯作者")){
      if has(get(k)){notes.push([#l：#get(k)])}
    }
    for a in authors.filter(a=>has(a.at("email",default:""))){notes.push([#a.name　E-mail: #a.email])}
  }
  let note-body=if notes.len()>0{
    line(length:33%,stroke:.45pt)
    for n in notes{row(n,fs:7.5pt,pitch:13.7pt,gap:1pt)}
  }
  let front={
    row(meta.title,fs:22pt,weight:"bold",where:center,pitch:29pt,gap:12pt,sticky:true)
    row(names(),fs:12pt,face:zh-kai,where:center,pitch:18pt,gap:10pt,sticky:true)
    if has(address()){row([(#address())],fs:7.5pt,face:zh-serif,where:center,pitch:12pt,gap:3pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],face:zh-kai,gap:5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],face:zh-kai)}
    row(get("title_en"),fs:16pt,face:latin-serif,where:center,pitch:24pt,weight:"bold",gap:8pt,sticky:true)
    row(names(en:true),fs:10.5pt,face:latin-serif,where:center,pitch:15.7pt,gap:4pt,sticky:true)
    if has(address(en:true)){row([(#address(en:true))],fs:7.5pt,face:latin-serif,where:center,pitch:11.5pt,gap:3pt)}
    if has(slot("abstract-en")){row([#text(size:9pt,weight:"bold")[Abstract: ]#slot("abstract-en")],face:latin-serif,gap:5pt)}
    if meta.keywords_en_list.len()>0{row([#text(size:9pt,weight:"bold")[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif)}
  }
  context{
    if notes.len()>0 and measure(note-body,width:415.3pt).height < 145pt{
      place(bottom,float:true,clearance:8pt,note-body)
      front
    }else{front;note-body}
  }
  set heading(numbering:"1.1.1")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.2pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.2pt,justify:false)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:1):set block(above:5.2pt,below:5.2pt,sticky:true)
  show heading.where(level:2):set block(above:5.2pt,below:5.2pt,sticky:true)
  show heading.where(level:3):item=>[#h(-2em)#text(font:zh-strong)[#counter(heading).display(item.numbering)]　#text(font:zh-kai,item.body)　]
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:5.2pt,below:5.2pt)
  set table(align:left+top)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1.1"):h=>if h.body in ([引言],[Introduction],[前言]){
      heading(level:1,numbering:none,h.body)
      counter(heading).update(0)
    }else{h}
    oni-run-in-headings(slot("body"),levels:(3,))
  }
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){render-appendix(oni-run-in-headings(slot("appendix"),levels:(3,)))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
    render-bib(slot("bibliography"),size:7.5pt,leading:4pt,hanging-indent:1.4em)
  }
}
