#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:9pt,top-edge:9pt)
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
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}#if is-contact(a){super[†]}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(width:595.3pt,height:808pt,margin:(left:53.85pt,right:53.85pt,top:87.9pt,bottom:51pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front={
    row([#meta.title#if not meta.is_blind and (has(get("funding")) or has(get("received")) or has(get("revised"))){super("*")}],fs:18pt,face:zh-strong,weight:"bold",where:center,gap:6pt,pitch:24pt)
    if has(names()){row(names(),fs:14pt,face:zh-fangsong,where:center,gap:4pt,pitch:19pt)}
    if has(address()){row([（#address()）],fs:8pt,where:center,pitch:12pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],inset:21pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:21pt)}
    if has(get("classification")) or has(get("document_code")){
      row([
        #if has(get("classification")){[#text(font:zh-strong)[中图分类号：]#get("classification")　]}
        #if has(get("document_code")){[#text(font:zh-strong)[文献标志码：]#get("document_code")]}
      ],inset:21pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,where:center,gap:6pt,pitch:19pt,weight:"bold")}
    if has(names(en:true)){row(names(en:true),fs:12pt,face:latin-serif,where:center,pitch:17pt)}
    if has(address(en:true)){row([(#address(en:true))],fs:8pt,face:latin-serif,where:center,pitch:12pt)}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif,inset:21pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,inset:21pt)}
  }
  let notes=()
  if not meta.is_blind{
    let dates=(("received","* 收稿日期"),("revised","修订日期")).filter(((k,_))=>has(get(k))).map(((k,l))=>[#strong[#l：]#get(k)])
    if dates.len()>0{notes.push(dates.join([　]))}
    for (k,l) in (("funding","基金项目"),("first_author","第一作者"),("corresponding","† 通信作者")){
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
    let w=487.6pt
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
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:2):set text(size:12pt,top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.body in ([引言],[前言],[序言]){
      counter(heading).update(0)
      [0　#h.body]
    }else{h}
  }
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt,pitch:19.5pt)}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(slot("appendix")){render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]})}
  if has(get("notation")){row([#strong[符号表：]#get("notation")],fs:9pt,pitch:14.5pt)}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:9pt,below:4pt,sticky:true,text(font:zh-strong,size:12pt)[参考文献：])
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }
  if not meta.is_blind and has(get("author_profile")){
    block(width:100%,above:9pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[作者简介：])
    row(get("author_profile"),fs:9pt,pitch:14.5pt)
  }
}
