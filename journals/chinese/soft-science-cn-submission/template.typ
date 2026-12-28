#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let marker-lines=g("affiliation_marks").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
  let choice(u)=marker-lines.find(x=>x.first()==u)
  let num(u)=if choice(u)!=none{choice(u).last()}else{str(units.position(n=>n==u)+1)}
  let show-marks=units.len()>1 or marker-lines.len()>0
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if show-marks and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{[, ]}else{[，]})
  let addresses(en:false)={
    let custom=g(if en{"affiliation_display_en"}else{"affiliation_display"})
    if ok(custom){[(#custom)]}else{
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if show-marks{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
    }
  }
  let row(c,fs:12pt,pitch:15.6pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left,linebreaks:"optimized")
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,y:72pt),numbering:none,header:none,footer:none)
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:60mm,stroke:.5pt),clearance:10pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let notes=if blind{()}else{
    let fields=(("received_date","收稿日期："),("funding","基金项目："),("author_bios","作者简介："))
    fields.filter(v=>ok(g(v.first()))).map(v=>[#v.last()#g(v.first())])
  }
  let front-note=notes.join(linebreak())
  let is-front(f)=notes.len()>0 and f.body==front-note
  show footnote.entry:e=>context{
    set text(font:cn,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    if is-front(e.note){e.note.body}else{[#link(e.note.location(),numbering(e.note.numbering,..counter(footnote).at(e.note.location()))) #e.note.body]}
  }
  context{
    let natural=measure(text(font:hei,size:15pt,weight:"bold",meta.title)).width
    let available=451.28pt
    let lines=calc.max(1,calc.ceil(natural/available))
    let title-width=if lines==1{available}else{calc.min(available,natural/lines+30pt)}
    align(center,block(width:title-width,above:0pt,below:8pt,{
      row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],front-note)}],fs:15pt,pitch:19.5pt,font:hei,weight:"bold",below:0pt)
    }))
  }
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{
    row(names(),fs:12pt,pitch:15.6pt,font:zh-kai,below:3pt)
    row(addresses(),fs:12pt,pitch:15.6pt,font:zh-kai,below:12pt)
  }
  if ok(sl("abstract")){
    row([#text(font:hei)[摘要：]#sl("abstract")],fs:12pt,pitch:15.6pt,font:zh-kai,at:left)
  }
  if meta.keywords_list.len()>0{row([#text(font:hei)[关键词：]#meta.keywords_list.join("；")],fs:12pt,pitch:15.6pt,font:zh-kai,at:left)}
  if ok(g("doi")){row([#strong[DOI：]#g("doi")],at:left)}
  if ok(g("classification")) or ok(g("article_code")) or ok(g("document_code")){
    row([#if ok(g("classification")){[中图分类号：#g("classification")#h(1em)]}#if ok(g("document_code")){[文献标识码：#g("document_code")#h(1em)]}#if ok(g("article_code")){[文章编号：#g("article_code")]}],font:hei,at:left)
  }
  if ok(g("title_en")){row(g("title_en"),fs:15pt,pitch:19.5pt,font:latin-serif,weight:"bold",above:12pt,below:8pt)}
  if authors.len()>0{
    row(names(en:true),fs:12pt,pitch:15.6pt,font:latin-serif,below:3pt)
    row(addresses(en:true),fs:12pt,pitch:15.6pt,font:latin-serif,below:12pt)
  }
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:12pt,pitch:15.6pt,font:cn,at:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:12pt,pitch:15.6pt,font:cn,at:left)}
  v(15.6pt)
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:cn,size:12pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading.where(level:1):set text(font:hei,size:14pt,weight:"bold")
  show heading.where(level:1):set block(above:6pt,below:6pt)
  show heading.where(level:2):set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:3):set text(font:cn,size:12pt,weight:"regular")
  show heading.where(level:4):set text(font:cn,size:12pt)
  show heading.where(level:1):h=>context{if intro and h.numbering!=none and counter(heading).get().first()==1 and h.body==first.body{block(sticky:true,above:6pt,below:6pt,h.body)}else{h}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:hei,size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  let source-note(k,n)={
    let x=g(k).split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and ok(x.last())).find(x=>x.first()==str(n))
    if x!=none{row([资料来源：#x.last()],fs:9pt,pitch:13pt,at:left,above:4pt)}
  }
  let bilingual-tail(tail,n,kind)={
    show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]}
    tail
  }
  let table-note(tail)={show block:x=>if x.body.func()==align{x};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let token=("soft-science-table",f.location())
      let headers=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:15.6pt,below:f.gap,{
        metadata(token)
        f.caption
        row(bilingual-tail(tail,n,[Table]),fs:10pt,pitch:14pt,font:latin-serif,weight:"bold")
      })
      set align(center)
      show block:set block(breakable:true)
      if headers!=none and headers.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let continuation=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,align:center,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){
            block(width:100%,above:0pt,below:0pt,{
              text(font:hei,size:10pt,weight:"bold")[表#n（续）]
              v(4pt)
            })
          }
        })
        table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
          table.header(continuation,table.hline(stroke:.75pt),..headers.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
      table-note(tail)
      source-note("table_sources",n)
      v(15.6pt)
    }
  }
  show figure.where(kind:image):f=>context{
    show grid: g=>block(breakable:false,sticky:true,g)
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      block(width:100%,above:15.6pt,below:15.6pt,align(center,{
        bits.first()
        table-note(tail)
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:10pt,pitch:14pt,font:latin-serif,weight:"bold")
        source-note("figure_sources",n)
      }))
    }
  }
  body
  if ok(sl("appendix")){{
      let ap-content=sl("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],at:left,above:8pt)}
  if slots.bib_entries.len()>0 or sl("bibliography") not in (none,[],[ ]){
    block(width:100%,sticky:true,above:15.6pt,below:5.1pt,align(center,text(font:hei,size:10.5pt)[参 考 文 献]))
    let manual=slots.at("bib_manual",default:none)
    if manual not in (none,[],[ ]) {render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:22pt)}
    if slots.bib_entries.len()>0{
      set text(font:cn,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      let overrides=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      for e in slots.bib_entries{
        let full=overrides.find(x=>x.first()==e.key)
        let entry=if full!=none{text(full.last())}else{e.body}
        [#block(width:100%,breakable:false,grid(columns:(22pt,1fr),align:left+top,e.label,entry))#if e.target!=none{label(e.target)}]
      }
    }
  }
}
