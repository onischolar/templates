#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)+")").dedup()
  let corr(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}#if corr(a){super("*")}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1)) #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:51.8pt,y:57pt),numbering:"1",number-align:right+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:14pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,pitch:16pt,gap:3pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:true)
      align(left,c)
    })
  }
  let front={
    row(meta.title,fs:22pt,face:zh-strong,pitch:38pt,gap:8pt,weight:"bold",sticky:true)
    row(names(),fs:14pt,face:zh-kai,pitch:20pt,gap:6pt,sticky:true)
    for (i,u) in units.enumerate(){row([#(i+1)) #u.name],fs:7.5pt,pitch:13pt,gap:1pt)}
    if not meta.is_blind{
      if has(get("corresponding")){row([通信作者：#get("corresponding")],fs:7.5pt,pitch:13pt)}
      else{for a in authors.filter(a=>has(a.at("email",default:""))){row([#a.name　E-mail: #a.email],fs:7.5pt,pitch:13pt)}}
    }
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　　要　]#slot("abstract")],gap:7pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词　]#meta.keywords_list.join("；")],gap:1pt)}
    if has(get("classification")){row([#text(font:zh-strong)[分类号　]#get("classification")],gap:1pt)}
    row(get("title_en"),fs:15pt,face:latin-serif,pitch:23pt,gap:10pt,weight:"bold",sticky:true)
    if has(names(en:true)){row(emph(names(en:true)),fs:11pt,face:latin-serif,pitch:16pt,gap:4pt)}
    for (i,u) in units.enumerate(){
      if en-unit(u)!=none{row([#(i+1)) #emph(en-unit(u).name_en)],fs:7.5pt,face:latin-serif,pitch:13pt,gap:1pt)}
    }
    if not meta.is_blind and has(get("corresponding_en")){row([Corresponding author: #get("corresponding_en")],fs:7.5pt,face:latin-serif,pitch:13pt)}
    if has(slot("abstract-en")){row([#strong[ABSTRACT　]#slot("abstract-en")],face:latin-serif,gap:7pt)}
    if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS　]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:1pt)}
  }
  let notes=()
  if has(get("received")){notes.push([收稿日期：#get("received")])}
  if not meta.is_blind{
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_profile")){notes.push([作者简介：#get("author_profile")])}
  }
  let note-body=if notes.len()>0{
    line(length:30%,stroke:.45pt)
    for n in notes{row(n,fs:7.5pt,pitch:12pt,gap:1pt)}
  }
  context{
    if measure(front,width:491.7pt).height+measure(note-body,width:491.7pt).height < 615pt{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:7pt,note-body)}
    }else{
      set page(..frame,columns:1)
      if notes.len()>0 and measure(note-body,width:491.7pt).height < 145pt{
        place(bottom,float:true,clearance:7pt,note-body)
        front
      }else{front;note-body}
    }
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,justify:false)
  show heading:set block(above:5.5pt,below:5.5pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:8pt,top-edge:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:5.5pt,below:5.5pt)
  set table(align:left+top)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([引言],[Introduction],[前言]){
      heading(level:1,numbering:none,h.body)
      counter(heading).update(0)
    }else{h}
    slot("body")
  }
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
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
    block(width:100%,above:7pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参 考 文 献])
    render-bib(slot("bibliography"),size:8pt,leading:4pt,hanging-indent:1.5em)
  }
}
