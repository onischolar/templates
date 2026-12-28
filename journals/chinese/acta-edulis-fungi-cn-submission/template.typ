#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let display-name(a,en:false)=a.at(if en{"name_en"}else{"name"},default:"")
  let names(en:false)=authors.map(a=>{
    let name=display-name(a,en:en)
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(idx)
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.name==get("corresponding_name") and ok(get("corresponding_name")){super("*")}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let entries=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if entries.len()>0{[(#entries.join([; ]))]}
  }
  let row(c,fs:9pt,pitch:16.8pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let pair(label,k,en:false)=if named and ok(get(k)){row([#text(font:if en{latin-serif}else{zh-strong})[#label] #get(k)],fs:9pt,pitch:13pt,font:if en{latin-serif}else{zh-serif})}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:18pt,pitch:24pt,font:zh-strong,weight:"bold",at:center,below:10.5pt)
    row(names(),fs:12pt,pitch:18pt,font:zh-serif,at:center)
    for u in units{row([#if units.len()>1{[#idx(u). ]}#u],fs:10.5pt,pitch:16pt,font:zh-serif,at:center)}
    if ok(sl("abstract")){row([#h(21pt)#text(font:zh-strong,size:12pt)[摘要：]#sl("abstract")],fs:10.5pt,pitch:16pt,font:zh-serif,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#h(21pt)#text(font:zh-strong,size:12pt)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:16pt,font:zh-serif)}
    row(get("title_en"),fs:14pt,pitch:19.3pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    row(names(en:true),fs:10.5pt,pitch:15.9pt,font:latin-serif,at:center)
    for u in units{let tr=translated(u);if tr!=none{row([#if units.len()>1{[#idx(u). ]}#tr.name_en],fs:10.5pt,pitch:15.9pt,font:latin-serif,at:center)}}
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:15.9pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.9pt,font:latin-serif,below:16.8pt)}
  }
  let notes()={
    if named{
      pair([基金项目：],"funding")
      pair([第一作者简介：],"author_bio")
      pair([通讯作者简介：],"correspondence")
    }
  }
  let body=sl("body")
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-kai,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-strong,size:9pt)
  set figure.caption(separator:h(.5em))
  set table(align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-caption-en-above
  context{
    let n=measure(block(width:100%,notes()),width:159.2mm).height
    let present=named and (ok(get("funding")) or ok(get("author_bio")) or ok(get("correspondence")))
    let short=present and n<=40pt
    let footer()=context{
      if here().page()==1 and short{notes()}
      align(center,text(font:latin-serif,size:9pt)[#counter(page).display("1")])
    }
    set page(footer:footer(),footer-descent:4pt)
    front()
    if present and not short{notes()}
    v(12pt)

    body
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
    if ok(sl("appendix")){render-appendix(sl("appendix"), bare:{heading(numbering:none)[附录]})}
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[致谢：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      render-bib(sl("bibliography"),size:9pt,leading:4pt)
    }
  }
}
