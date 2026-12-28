#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.affiliation_list).flatten().filter(u=>u.name not in (none,""))
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let listed=a.affiliation_list.filter(u=>u.name in units and (
      not en or records.any(r=>r.name==u.name and r.at("name_en",default:"") not in (none,""))
    ))
    let ix=listed.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  })
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#if units.len()>1{[#(i+1). ]}#name]}
  }).filter(x=>x!=none)
  let size=10.5pt
  let pitch=16.2pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:20mm,top:20mm,bottom:15mm),
    columns:2,numbering:"1",footer:context align(if calc.odd(here().page()){right}else{left},
      text(size:10pt,"- " + str(counter(page).get().first()) + " -")))
  set columns(gutter:8mm)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{
      let counts=counter(heading).at(hd.location())
      let heads=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      if hd.numbering=="1.1" and counts.len()>0 and heads.len()>0 and heads.first().body in ([引言],[引 言],[引　言]) {
        counts.at(0)=calc.max(0,counts.first()-1)
      }
      numbering(hd.numbering,..counts)
    }
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      text(font:if hd.level==1{zh-serif}else{zh-sans},size:if hd.level==1{14.5pt}else{size},[#n#h(.8em)#hd.body])
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:center,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let front={
    full(meta.title,font:zh-sans,size:18pt,gap:12pt)
    if authors.len()>0{
      full(names().join("　"),font:zh-fangsong,size:14pt)
      let u=unit-line()
      if u.len()>0{full([（#u.join("；")）],size:9.5pt,gap:3pt)}
    }
    if has("abstract") or meta.keywords_list.len()>0{
      block(width:100%,above:pitch,below:lead,{
        set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
        if has("abstract"){
          grid(columns:(13mm,1fr),gutter:0pt,align:(left+top,left+top),
            text(font:zh-sans)[摘　要],s("abstract"))
        }
        if meta.keywords_list.len()>0{
          grid(columns:(13mm,1fr),gutter:0pt,align:(left+top,left+top),
            text(font:zh-sans)[关键词],meta.keywords_list.join("；"))
        }
      })
    }
    if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
      if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:10pt)}
      if authors.len()>0{
        let en=names(en:true)
        if en.len()>0{full(en.join(", "),font:latin-serif,size:9.5pt)}
        let u=unit-line(en:true)
        if u.len()>0{full([(#u.join("; "))],font:latin-serif,size:9.5pt,gap:3pt)}
      }
      if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,where:left)}
      if meta.keywords_en_list.len()>0{
        full([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,where:left)
      }
    }
  }
  place(top,scope:"parent",float:true,clearance:pitch,front)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:.4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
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
  if has("appendix"){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind{
    if g("funding")!=""{full(g("funding"),font:zh-kai,where:left)}
    if g("corresponding_author")!=""{full([（通讯作者：#g("corresponding_author")）],where:right)}
    if has("acknowledgements"){full([致谢：#s("acknowledgements")],font:zh-kai,where:left)}
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,align(center,text(font:zh-sans,size:10.5pt)[注释及参考文献]))
    render-bib(s("bibliography"),size:9pt,leading:pitch - 9pt,hanging-indent:2em)
  }
}
