#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let names=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let author(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in names).dedup()
      .map(u=>str(names.position(x=>x==u)+1))
    [#name#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #[#(i+1). ]#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:32mm,bottom:25mm),columns:2,header:context{
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let n=counter(page).get().first()
    grid(columns:(1fr,6fr,1fr),align:(left,center,right),
      if calc.odd(n){[]}else{str(n)},[高电压技术#linebreak()High Voltage Engineering],if calc.odd(n){str(n)}else{[]})
    line(length:100%,stroke:.5pt)
  })
  set columns(gutter:7.8mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,{
    row(meta.title,size:22pt,pitch:30pt,font:zh-strong,weight:"bold",where:center)
    v(6pt)
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:14pt,pitch:20pt,font:zh-fangsong,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:10.5pt,pitch:16pt,font:zh-kai)}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],size:9pt,pitch:14pt,font:zh-serif)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:14pt,font:zh-serif)}
    if has(g("classification")) or has(g("document_code")) or has(g("doi")){
      row([#if has(g("classification")){[中图分类号：#g("classification")　]}
      #if has(g("document_code")){[文献标志码：#g("document_code")　]}
      #if has(g("doi")){[DOI: #g("doi")]}],size:9pt,pitch:14pt,font:zh-serif)
    }
    if has(g("title_en")){
      v(6pt)
      row(g("title_en"),size:12pt,pitch:18pt,font:latin-serif,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10pt,pitch:15.8pt,where:center)}
    if names.any(u=>has(en-unit(u))){row([(#units(en:true))],font:latin-serif,size:10pt,pitch:15.8pt,where:center)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:14pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:14pt)}
  })
  let notes=if named and ("funding","funding_en").any(k=>has(g(k))){
    block(width:100%,{
      line(length:30%,stroke:.5pt)
      for (k,label) in (("funding","基金项目"),){
        if has(g(k)){row([#label：#g(k)],size:9pt,pitch:12.5pt)}
      }
      if has(g("funding_en")){row(g("funding_en"),size:9pt,pitch:12.5pt,font:latin-serif)}
    })
  }else{[]}
  context{
    if query(footnote).len()>0 or measure(front,width:482pt).height+measure(notes,width:482pt).height>625pt{
      set page(columns:1)
      if has(notes){place(bottom,float:true,clearance:12pt,notes)}
      front
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has(notes){place(bottom,scope:"parent",float:true,clearance:12pt,notes)}
    }
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",nums.pos().first()-1,..nums.pos().slice(1))#h(1em)],supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:10pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  s("body")
  place.flush()
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献　References],size:12pt,font:zh-strong,weight:"bold",where:center))
    let mapping(k)={
      let result=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{result.insert(parts.first(),parts.slice(1).join("="))}
      }
      result
    }
    let ov=mapping("reference_override")
    let tr=mapping("translated_refs")
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    if slots.bib_entries.len()>0 and (ov.len()>0 or tr.len()>0){
      render-bib(slots.at("bib_manual",default:none),size:7.5pt,leading:4.5pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        if tr.keys().contains(e.key) and has(tr.at(e.key)){c=[#c#linebreak()#tr.at(e.key)]}
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:7.5pt,leading:4.5pt)
    }else{render-bib(slots.bibliography,size:7.5pt,leading:4.5pt)}
  }
  if named and has(s("biography")){
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    block(sticky:true,row([作者简介],size:9pt,font:zh-strong,weight:"bold"))
    s("biography")
  }
  if has(s("appendix")){
    place.flush()
    set page(columns:1)
    pagebreak(weak:true)
    let ap=s("appendix")
    let xs=ap.fields().at("children",default:(ap,))
    let is-head(c)=c.func()==heading and c.fields().at("level",default:c.fields().at("depth",default:1))==1
    let first=xs.position(is-head)
    let k=counter("hve-appendix")
    let restart()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let appnum(n)=numbering("A1",calc.max(1,k.get().first()),n)
    restart()
    counter(heading).update(0)
    set heading(numbering:(n,..rest)=>numbering("A1.1",calc.max(1,k.get().first()),..rest.pos()))
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>"("+appnum(n)+")")
    let aphead(c)=block(width:100%,above:8pt,below:8pt,sticky:true,
      align(left,text(font:zh-strong,size:12pt,c)))
    show heading.where(level:1):h=>{
      k.step()
      restart()
      context{
        let name=[附录 #k.display("A")]
        aphead(if h.body in ([],[附录]){name}else{[#name　#h.body]})
      }
    }
    if first==none{aphead([附录 A]);ap}else{
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      xs.at(first)
      prefix.join()
      xs.slice(first+1).join()
    }
  }
  if named and has(s("project-description")){
    if not has(s("appendix")){set page(columns:1)}
    block(sticky:true,row([基金项目介绍],size:12pt,font:zh-strong,weight:"bold"))
    s("project-description")
  }
}
