#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:)) = {
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let present(c)=c not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>present(u.name))
  let units=raw.dedup(key:u=>u.name)
  let names(en:false)=authors.filter(a=>not en or present(a.at("name_en",default:none))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    name
  }).join(if en{", "}else{"，"})
  let addresses=units.map(u=>u.name).join("；")
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{box(stroke:.35pt,radius:50%,inset:.8pt,text(size:.7em,str(n)))}
  let ank(i)=label("mder-note-"+str(i))
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("mder-note")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body))<mder-endnote>#super(link(ank(i),circ(i)))]
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22mm,top:24mm,bottom:22mm),columns:2,
    numbering:"· 1 ·",
    number-align:bottom+center,
    footer-descent:14pt)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,fs:10.5pt,pitch:15.75pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(
    width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
      align(where,c)
    })
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let front={
    row(meta.title,fs:20pt,pitch:27pt,font:zh-strong,weight:"bold",where:center,below:10pt)
    if authors.len()>0{row(names(),fs:12pt,pitch:18pt,font:zh-kai,where:center,below:6pt)}
    if present(slot("abstract")){
      row([#text(font:zh-strong)[摘要：]#slot("abstract")],fs:10pt,pitch:15.75pt,below:4pt)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10pt,pitch:15.75pt,below:4pt)
    }
    let ids=(("中图分类号：","clc"),("文献标识码：","document_code")).filter(((lab,k))=>present(get(k)))
    if ids.len()>0{row(ids.map(((lab,k))=>[#text(font:zh-strong,lab)#get(k)]).join("　　"),fs:9pt,pitch:14pt)}
  }
  place(top,scope:"parent",float:true,clearance:15.75pt,front)
  let head-info=if named and (present(get("funding")) or present(get("author_bio")) or present(addresses)){
    {
      line(length:32%,stroke:.45pt)
      if present(get("funding")){row([#text(font:zh-strong)[基金项目：]#get("funding")],fs:8.5pt,pitch:12.75pt,below:4pt)}
      if present(get("author_bio")){row([#text(font:zh-strong)[作者简介：]#get("author_bio")],fs:8.5pt,pitch:12.75pt,below:4pt)}
      if present(addresses){row([#text(font:zh-strong)[作者单位：]#addresses],fs:8.5pt,pitch:12.75pt)}
    }
  }else{[]}
  if present(head-info){place(bottom,scope:"parent",float:true,clearance:12pt,head-info)}
  let hn(..n)={
    let p=n.pos()
    if p.len()==1{numbering("一、",p.last())}
    else if p.len()==2{numbering("（一）",p.last())}
    else if p.len()==3{numbering("1.",p.last())}
    else{numbering("(1)",p.last())}
  }
  set heading(numbering:hn)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show figure.where(scope:"column"):f=>{place.flush();f}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt,font:zh-strong)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  // Body notes are collected in endnotes; do not repeat them underneath full-width figures.
  show: oni-figures.with(layout:p=>{
    if p.above {p.caption; if p.kind==table {v(3pt)}; p.body} else {p.body; p.caption}
    if p.translated!=none {block(above:.35em,p.translated)}
    if p.note!=none {block(above:.35em,align(left,text(size:.85em,p.note)))}
  })
  {
    show footnote:n=>note-show(n)
    slot("body")
    if present(slot("appendix")){{
      let ap-content=slot("appendix")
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
    if named and present(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  }
  place.flush()
  context {
    let notes=query(<mder-endnote>)
    if notes.len()>0{
      block(width:100%,sticky:true,above:9pt,below:5pt,text(font:zh-strong)[注释：])
      set text(size:9pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4.5pt,spacing:4.5pt)
      for n in notes{
        let (i,b)=n.value
        par([#metadata(none)#ank(i)#link(n.location(),circ(i))#h(.4em)#unnest(b)])
      }
    }
  }
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or present(manual){
    heading(numbering:none)[参考文献：]
    let corrections=get("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and present(x.last()))
    let numbered=entries.any(e=>e.label!=none)
    let sorted=if numbered {entries}else{
      entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
    }
    let items=sorted.enumerate().map(((i,e))=>{
      let exact=corrections.find(x=>x.first()==e.key)
      if not numbered {e.insert("label",[#("["+str(i+1)+"]")])}
      if exact!=none{e.insert("body",text(exact.last()))}
      e
    })
    if present(manual){render-bib(manual,size:9pt,leading:4.5pt)}
    if items.len()>0{{set text(size:9pt);oni-bib-default(mode:"hanging",entries:items,leading:4.5pt)}}
  }
  if present(get("received")){row([收稿日期：#get("received")],fs:9pt,pitch:13.5pt,where:right,above:6pt)}
  let tail={
    if present(get("title_en")){row(get("title_en"),fs:14pt,pitch:20pt,font:latin-serif,weight:"bold",where:center,below:6pt)}
    if present(names(en:true)){row(names(en:true),fs:11pt,pitch:16pt,font:latin-serif,where:center,below:8pt)}
    if present(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,fs:10.5pt,pitch:17pt,below:5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,fs:10.5pt,pitch:17pt)}
  }
  if present(tail){place(auto,scope:"parent",float:true,clearance:16pt,tail)}
}
