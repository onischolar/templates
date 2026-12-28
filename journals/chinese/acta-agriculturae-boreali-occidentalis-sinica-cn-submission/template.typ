#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-strong,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0 or a.at("corresponding",default:false){super([#ns.join(",")#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:zh-serif,bold:true,a:center,sticky:true)
  row(authorline(),size:12pt,font:zh-fangsong,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([(#u.join("；"))],size:7.5pt,a:center,sticky:true)}
  show footnote.entry:set text(size:7.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and ((f("received"),f("revised"),f("funding"),f("author_bio"),f("correspondence"),f("contact")).any(has) or mail.len()>0){
    footnote(numbering:_=>[],{
      if has(f("received")) or has(f("revised")){
        if has(f("received")){[收稿日期：#f("received")]}
        if has(f("revised")){h(1em);[修回日期：#f("revised")]}
        parbreak()
      }
      if has(f("funding")){[基金项目：#f("funding")];parbreak()}
      if has(f("author_bio")){[第一作者：#f("author_bio")];parbreak()}
      if has(f("correspondence")) or mail.len()>0{[通信作者：#f("correspondence")#if mail.len()>0{[ E-mail: #mail.join("; ")]}];parbreak()}
      if has(f("contact")){[联系方式：#f("contact")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],size:9pt,font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,font:zh-serif)}
  if has(f("clc")){row([#strong[中图分类号：]#f("clc")],size:9pt)}
  row(f("title_en"),font:latin-serif,size:16pt,bold:false,a:center,sticky:true)
  row(authorline(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{row([(#eu.join("; "))],size:7.5pt,font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  set heading(numbering:"1.1.1.1")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:4):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:1):it=>{
    if it.body in ([引言],[前言],[Introduction]){
      counter(heading).update(0)
    }else{
      block(width:100%,above:5.25pt,below:5.25pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])
    }
  }
  show heading.where(level: 2):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level: 4):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:3):it=>text(font:zh-kai,size:10.5pt)[#if it.numbering!=none{counter(heading).display(it.numbering);h(.6em)}#it.body　]
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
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
  if has(s("appendix")){render-appendix(s("appendix"), transform:x=>oni-run-in-headings(x,levels:(3,)))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献 Reference：],font:zh-strong,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:7.5pt,leading:4pt,hanging-indent:2em)
  }
  if not meta.is_blind{
    if has(f("received")) or has(f("revised")){row([#if has(f("received")){[#strong[Received ]#f("received")]}#if has(f("revised")){h(1em);[#strong[Returned ]#f("revised")]}],size:9pt,font:latin-serif)}
    if has(f("funding_en")){row([#strong[Foundation item ]#f("funding_en")],size:9pt,font:latin-serif)}
    if has(f("author_bio_en")){row([#strong[First author ]#f("author_bio_en")],size:9pt,font:latin-serif)}
    if has(f("correspondence_en")){row([#strong[Corresponding author ]#f("correspondence_en")],size:9pt,font:latin-serif)}
  }
}

