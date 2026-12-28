#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let current=a.affiliation_list.map(u=>u.name).filter(v=>v!="").dedup()
    if current.len()>0{current}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let allunits=aa.map(a=>a.affiliation_list).flatten()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{let match=allunits.find(a=>a.name==u and a.at("name_en",default:"")!="");if match!=none{match.name_en}else{en-units.at(i,default:"")}}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let base=(paper:"a4",margin:(x:20mm,top:30mm,bottom:27mm),footer:none,numbering:none)
  let header=context{
    let p=here().page()
    let vol=g("volume")
    let iss=g("issue")
    let date=g("issue_date")
    let title=if g("short_title")!=""{g("short_title")}else{meta.title}
    move(dy:if p==1{20pt}else{0pt},{
    if p==1{
      row(grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),
        if vol!="" or iss!=""{[第 #vol 卷 第 #iss 期]}else{[]},[华北电力大学学报],
        if vol!="" or iss!=""{[Vol. #vol No. #iss]}else{[]}),size:9pt,step:11pt)
      row(grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),date,[Journal of North China Electric Power University],g("issue_date_en")),size:9pt,step:11pt)
    }else if calc.even(p){
      row(grid(columns:(1fr,4fr,1fr),align:(left,center,right),str(p),[华北电力大学学报],date),size:9pt,step:12pt)
    }else{
      let running=if aa.len()>1{[#aa.first().name 等：#title]}else if aa.len()==1{[#aa.first().name：#title]}else{title}
      row(grid(columns:(1fr,4fr,1fr),align:(left,center,right),if iss!=""{[第 #iss 期]}else{[]},running,str(p)),size:9pt,step:12pt)
    }
    v(4pt)
    if p==1{
      block(width:100%,height:1.5pt,above:0pt,below:0pt,{
        place(top,line(length:100%,stroke:.45pt))
        place(top,dy:1pt,line(length:100%,stroke:.5pt))
      })
    }else{line(length:100%,stroke:.5pt)}
    })
  }
  let front={
    v(20pt)
    if not blind and g("doi")!=""{row([doi：#g("doi")],size:9pt,step:17pt,font:ens,after:12pt)}
    if meta.title!=""{row(meta.title,size:20pt,step:36.8pt,font:zh-sans,w:"regular",centred:true,after:18pt)}
    if aa.len()>0{
      row(people(),size:14pt,step:20pt,font:(..latin-serif,..zh-kai),centred:true)
      if units.len()>0{row(affiliations(),size:9pt,step:13pt,centred:true)}
    }
    
    if has("abstract"){field([摘要：],slots.abstract,size:9pt,step:13.5pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标志码：]),("manuscript_no",[文章编号：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:14pt,step:20pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:9pt,step:13pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set columns(gutter:21.25pt)
  set page(..base,header:header,header-ascent:3.75mm,columns:2)
  context{
    if measure(front,width:170mm).height < 158mm{
      place(top,scope:"parent",float:true,clearance:0pt,front)
    }else{
      set page(..base,header:header,header-ascent:3.75mm,columns:1)
      front
      set page(..base,header:header,header-ascent:3.75mm,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{
      let lead=a.first()-if g("introduction_zero")== "关闭"{0}else{1}
      (lead,..a.slice(1)).map(str).join(".")
    }else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:zh)
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:7.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
  if has("appendix"){render-appendix(slots.appendix)}
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    slots.bibliography
  }
  if not blind{
    let bio=if has("biography"){slots.biography}else{g("first_author")}
    field([作者简介：],bio,size:9pt,step:13.5pt,head:zh)
    field([通信作者：],g("correspondence"),size:9pt,step:13.5pt,head:zh)
  }
}
