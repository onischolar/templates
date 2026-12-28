#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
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
  let col-count=if get("layout")=="单栏"{1}else{2}
  let paper=(paper:"a4",margin:(left:48.2pt,right:45.35pt,top:65.2pt,bottom:62.35pt),numbering:"1",number-align:center,header:align(center,[
    #text(font:zh-serif,size:8.5pt)[稀有金属材料与工程　 RARE METAL MATERIALS AND ENGINEERING]
    #line(length:100%,stroke:.4pt)
  ]))
  set page(..paper,columns:col-count)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,lang:"zh",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    if ok(get("stage")){row(get("stage"),fs:10.5pt,pitch:16pt,at:left)}
    if ok(get("innovation")){row([#strong[创新点：]#get("innovation")],fs:8.5pt,pitch:15.6pt)}
    row(meta.title,fs:22pt,pitch:30pt,font:zh-strong,weight:"bold",at:center,below:10.5pt)
    row(names(),fs:13pt,pitch:18pt,font:zh-kai,at:center)
    row(addresses(),fs:8.5pt,pitch:15.6pt,font:zh-serif,at:center)
    block(width:100%,inset:(x:21pt,y:0pt),{
    if ok(sl("abstract")){row([#text(font:zh-strong,size:9pt)[摘要：]#sl("abstract")],fs:8.5pt,pitch:15.6pt,font:zh-serif,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,size:9pt)[关键词：]#meta.keywords_list.join("；")],fs:8.5pt,pitch:15.6pt,font:zh-serif)}
    let descriptors=(
      if ok(get("classification")){[中图分类号：#get("classification")]},
      if ok(get("document_code")){[文献标志码：#get("document_code")]},
      if ok(get("article_number")){[文章编号：#get("article_number")]},
    ).filter(ok)
    if descriptors.len()>0{row(descriptors.join(h(1em)),fs:8.5pt,pitch:15.6pt)}
    })
  }
  let english()={
    row(get("title_en"),fs:13pt,pitch:20pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    row(names(en:true),fs:10.5pt,pitch:15pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:10.5pt,pitch:16.95pt,font:latin-serif,at:center)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16.95pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16.95pt,font:latin-serif,below:16.8pt)}
    if named and ok(get("author_bio_en")){row([#strong[Author biography: ]#get("author_bio_en")],font:latin-serif,fs:8.5pt,pitch:15.6pt)}
  }
  let notes()={
    if named{
      pair([收稿日期：],"received_date")
      pair([基金项目：],"funding")
      pair([第一作者：],"author_bio")
      pair([通讯作者：],"correspondence")
      pair([联系方式：],"contact")
    }
  }
  let body=sl("body")
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:13pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:6pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-strong,size:8.5pt)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  context{
    let present=named and ("funding","author_bio","correspondence","contact","received_date").any(k=>ok(get(k)))
    set footnote(numbering:n=>numbering("①",calc.max(1,n - int(present))))
    set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
    let frame=paper
    set page(..frame,columns:col-count)
    let full-front()=block(width:100%,front())
    if col-count==1{
      full-front()
    }else if measure(full-front(),width:487pt).height+22pt>730pt{
      set page(..frame,columns:1)
      full-front()
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,full-front())
    }
    if present{footnote(numbering:_=>[],notes())}
    body
    if ok(sl("appendix")){
      let app-label = [附录]
      let app = sl("appendix")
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
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[致谢：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献　References],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      let overrides=(:)
      for ln in get("reference_override").split("\n"){
        let bits=ln.split("=")
        if bits.len()>1 and bits.first()!=""{overrides.insert(bits.first(),bits.slice(1).join("="))}
      }
      if slots.bib_entries.len()>0 and overrides.len()>0{
        slots.at("bib_manual",default:none)
        let en=slots.bib_entries.enumerate().map(((i,e))=>{
          if ok(overrides.at(e.key,default:none)){
            if e.label==none{e.insert("label",[\[#(i+1)\]])}
            e.insert("body",overrides.at(e.key))
          }
          e
        })
        render-bib(oni-bib-default(mode:"hanging",entries:en),size:8.5pt,leading:7.1pt,hanging-indent:18pt)
      }else{render-bib(sl("bibliography"),size:8.5pt,leading:7.1pt,hanging-indent:18pt)}
    }
    if ok(get("title_en")) or ok(sl("abstract-en")) or meta.keywords_en_list.len()>0{
      let endmatter=block(width:100%,english())
      let short=measure(endmatter,width:499pt).height<=240pt
      if col-count==2{
        if short{place(bottom,scope:"parent",float:true,clearance:12pt,endmatter)}
        else{set page(..frame,columns:1);english()}
      }else if short{block(width:100%,breakable:false,english())}
      else{english()}
    }
  }
}
