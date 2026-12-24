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
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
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
  set page(width:612pt,height:859pt,margin:(x:81pt,top:81pt,bottom:66pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:20pt,pitch:27.5pt,font:zh-serif,weight:"bold",at:center,below:10.5pt)
    if ok(get("subtitle")){row([—#get("subtitle")],fs:15pt,pitch:20pt,font:zh-fangsong,at:center,below:8pt)}

    row(names(),fs:14pt,pitch:20pt,font:zh-fangsong,at:center)
    row(addresses(),fs:9pt,pitch:14pt,font:zh-serif,at:center)
    if ok(sl("abstract")){row([#h(21pt)#text(font:zh-strong,size:9pt)[摘要：]#sl("abstract")],fs:9pt,pitch:14.5pt,font:zh-kai,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#h(21pt)#text(font:zh-strong,size:9pt)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:14.5pt,font:zh-kai)}
    if ok(get("classification")) or ok(get("document_code")){
      row([#if ok(get("classification")){[中图分类号：#get("classification")]} #if ok(get("document_code")){[文献标志码：#get("document_code")]}],fs:9pt,pitch:14pt)
    }
  }
  let english()={
    block(sticky:true,breakable:true,width:100%,{
      row(get("title_en"),fs:12pt,pitch:18.5pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
      row(names(en:true),fs:10.5pt,pitch:17pt,font:latin-serif,at:center)
      for u in units{let tr=translated(u);if tr!=none{row([#if units.len()>1{[#idx(u). ]}#tr.name_en],fs:10.5pt,pitch:17pt,font:latin-serif,at:center)}}
    })
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:17pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:17pt,font:latin-serif,below:16.8pt)}
  }
  let notes()={
    if named{
      pair([基金项目：],"funding")
      pair([作者简介：],"author_bio")
      pair([联系信息：],"correspondence")
    }
  }
  let body=sl("body")
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else{"（"+str(n)+"）"}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:13pt,below:10pt,sticky:true,{
    set par(first-line-indent:0pt,leading:6.5pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(if it.level==1{center}else{left},text(font:if it.level==2{zh-strong}else{zh-serif},size:if it.level==1{12pt}else{10.5pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  let foot=counter(footnote)
  let mark(n,p)=context{
    let first=query(footnote).find(x=>x.location().page()==p)
    circ(if first==none{n}else{calc.max(1,n - foot.at(first.location()).first() + 1)})
  }
  set footnote(numbering:n=>context mark(n,here().page()))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    block(width:100%,[#h(2em)#link(loc,mark(foot.at(loc).first(),loc.page()))#h(.5em)#e.note.body])
  }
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
    let n=measure(block(width:100%,notes()),width:450pt).height
    let present=named and (ok(get("funding")) or ok(get("author_bio")) or ok(get("correspondence")))
    let short=present and n<=40pt
    let footer()=context{
      if here().page()==1 and short{notes()}
      align(if calc.odd(here().page()){right}else{left},text(font:latin-serif,size:10.5pt)[#counter(page).display("1")])
    }
    set page(footer:footer(),footer-descent:4pt)
    front()
    if present and not short{notes()}
    v(12pt)

    body
    if ok(sl("appendix")){heading(numbering:none)[附录];sl("appendix")}
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[致谢：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      {set text(font:zh-kai);render-bib(sl("bibliography"),size:9pt,leading:4pt)}
    }
    if ok(get("title_en")) or ok(sl("abstract-en")) or meta.keywords_en_list.len()>0{v(12pt);english()}
    if named and ok(get("author_contributions")){v(6pt);pair([作者贡献：],"author_contributions")}
  }
}
