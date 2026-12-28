#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let fmt(a,en:false)={
    let name=if en{let parts=a.name_en.split(" ");if parts.len()>1 {upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en}}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let grant=named and p(get("funding"))
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let frame=(paper:"a4",margin:(x:55.3pt,top:60.95pt,bottom:60.95pt),numbering:"1",number-align:center+bottom,footer-descent:35%)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:11.8pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let front=block(width:100%,{
    row(meta.title,fs:22pt,pitch:31.2pt,where:center,font:zh-sans,below:12pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("，"),fs:14pt,pitch:20pt,where:center,font:zh-serif)}
    if units.len()>0{row(units.enumerate().map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#u)]).join(linebreak()),fs:10.5pt,pitch:15.6pt,where:center,font:zh-serif,below:12pt)}
    pad(x:0pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘要：]#slot("abstract")],fs:9pt,pitch:15.6pt,font:zh-serif)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15.6pt,font:zh-serif)}
      if p(get("clc")) or p(get("document_code")){row([#if p(get("clc")){[#text(font:zh-sans)[中图分类号：]#get("clc")]}#if p(get("document_code")){[#if p(get("clc")){[　　]}#text(font:zh-sans)[文献标识码：]#get("document_code")]}])}
    })
    if p(get("title_en")){row(get("title_en"),fs:22pt,pitch:31.2pt,weight:"regular",where:center,font:latin-serif,above:10pt,below:7pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),fs:14pt,pitch:20pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#trans(u))]).join(linebreak()),fs:10.5pt,pitch:15.6pt,where:center,font:latin-serif,below:6pt)}
    pad(x:0pt,{
      if p(contact){row(text(style:"italic",[Corresponding author: #contact]),fs:9pt,pitch:15.6pt,where:center,font:latin-serif)}
      if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],pitch:15.6pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],pitch:15.6pt,font:latin-serif)}
    })
  })
  let notes=if named and (grant or p(get("funding_en")) or p(get("received_date")) or p(get("revised_date"))){
    block(width:100%,{
      line(length:35%,stroke:.45pt)
      if p(get("received_date")) or p(get("revised_date")){
        row([#if p(get("received_date")){[#strong[收稿日期：]#get("received_date")]}#if p(get("revised_date")){[#if p(get("received_date")){[；]}#strong[修订日期：]#get("revised_date")]}],fs:7.5pt,pitch:12pt)
      }
      if grant{row([#strong[基金项目：]#get("funding")],fs:7.5pt,pitch:12pt)}
      if p(get("funding_en")){row([#strong[Supported by:] #get("funding_en")],fs:7.5pt,pitch:12pt,font:latin-serif)}
    })
  }else{[]}
  context{
    if measure(front,width:484.7pt).height+measure(notes,width:484.7pt).height>625pt{
      set page(..frame,columns:1)
      front
      notes
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if p(notes){place(bottom,scope:"parent",float:true,clearance:10pt,notes)}
    }
  }
  let body=slot("body")
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2 {f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let b=block(width:100%,above:10pt,below:10pt,{
        align(center,panel);v(4pt);f.caption
        align(center,text(font:latin-serif,size:9pt,eng))
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,b)}else{b}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:9pt,eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:center,inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let main={
  body
  if p(slot("appendix")){{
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
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  }
  main
  let back={
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献：]))
    let tr=(:)
    if p(get("translated_refs")){
      for ln in get("translated_refs").split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{tr.insert(q.first(),q.slice(1).join("="))}
      }
    }
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(e.body)#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
  if named {
    let b1=get("first_bio")
    let b2=get("corresponding_bio")
    let ph1=slot("first-author-photo")
    let ph2=slot("corresponding-author-photo")
    if p(b1) or p(b2) or p(ph1) or p(ph2){
      row([作者简介：],fs:9pt,pitch:15.6pt,font:zh-sans,weight:"bold",above:9pt,below:3pt)
      let portrait(ph)={
        show figure.where(kind:image):f=>f.body.fields().at("children",default:(f.body,)).first()
        ph
      }
      let bio(b,ph)=block(width:100%,breakable:false,{
        if p(ph) and p(b){grid(columns:(auto,1fr),column-gutter:8pt,align:left+top,portrait(ph),row(b,fs:9pt,pitch:15.6pt))}
        else if p(ph){portrait(ph)}else if p(b){row(b,fs:9pt,pitch:15.6pt)}
      })
      if p(b1) or p(ph1){bio(b1,ph1)}
      if p(b2) or p(ph2){bio(b2,ph2)}
    }
    if p(get("contact")){row([#strong[联系信息：]#get("contact")],fs:9pt,pitch:15.6pt,above:5pt)}
  }
  if p(get("innovation")){row([#strong[创新点介绍：]#get("innovation")],fs:10.5pt,pitch:15.6pt,above:10pt)}
  }
  if p(back){
  set page(..frame,columns:1)
  back
  }
}
