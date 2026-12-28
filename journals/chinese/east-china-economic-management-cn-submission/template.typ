#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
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
  set footnote.entry(separator:none,gap:0pt,clearance:0pt)
  show footnote.entry: _=>[]
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  // The author editor exposes the structured affiliation list.  Number and
  // deduplicate its true names; legacy explicitly supplied rows are fallback only.
  let unit-rows=pv("author_units").split("\n")
  let all-units=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let rows=aa.enumerate().map(((i,a))=>{
    let actual=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x not in ("",none)).dedup()
    let v=unit-rows.at(i,default:"")
    if actual.len()>0{actual}else if v!=""{v.split("｜").filter(s=>s!="").dedup()}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let legacy-units=unit-rows.map(v=>v.split("｜").filter(x=>x!="")).flatten().dedup()
  let translated(u,i)={
    let actual=all-units.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"") not in (none,""))
    if actual!=none{actual.name_en}else if legacy-units.len()==0{en-units.at(i,default:"")}else if u in legacy-units{en-units.at(legacy-units.position(x=>x==u),default:"")}else{""}
  }
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{let n=a.at("name_en",default:"");if n not in ("",none){n}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{translated(u,i)}else{u}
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
  let base=(paper:"a4",margin:(x:31.75mm,y:28.6mm),header:none,footer:none,numbering:none)
  let front={
    if meta.title!=""{row(meta.title,size:9pt,step:31.2pt,font:zh,w:"bold",centred:true,after:8pt)}
    if aa.len()>0{
      row(people(),size:9pt,step:31.2pt,font:zh,w:"bold",centred:true,after:8pt)
      if units.len()>0{row(affiliations(),size:9pt,step:31.2pt,font:zh,w:"bold",centred:true,after:8pt)}
    }
    if has("abstract"){field([[摘要] ],slots.abstract,size:9pt,step:31.2pt,head:zh)}
    if meta.keywords_list.len()>0{field([[关键词] ],meta.keywords_list.join("；"),size:9pt,step:31.2pt,head:zh)}
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:9pt,step:31.2pt,font:ens,w:"bold",centred:true,after:8pt)}
    if people(en:true)!=[]{row(people(en:true),size:9pt,step:31.2pt,font:ens,w:"bold",centred:true,after:8pt)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:9pt,step:31.2pt,font:ens,w:"bold",centred:true,after:8pt)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:31.2pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:31.2pt,font:ens,head:ens)}
    v(7pt)
  }
  let details={
    if not blind{
      if g("funding")!="" or has("biography") or g("first_author")!=""{line(length:28%,stroke:.5pt)}
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:22.2pt,spacing:22.2pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:7.5pt,font:zh-sans)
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
  let notes=counter("journal-endnote")
  {
    show footnote: it=>{
      notes.step()
      context{
        let no=notes.get().first()
        let prefix=numbering("（1）",no)
        [#super(link(label("journal-endnote-"+str(no)),prefix))#metadata((no:no,prefix:prefix,body:it.body)) <journal-endnote-source>]
      }
    }
    slots.body
    if has("appendix"){
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  context{
    let items=query(<journal-endnote-source>)
    if items.len()>0{
      row([注 释：],size:10.5pt,step:15pt,font:zh-sans,w:"bold")
      for x in items{
        let p=x.value
        row([#p.prefix #p.body],size:9pt,step:20pt,font:(..latin-serif,..zh-kai))
        [#metadata(none)#label("journal-endnote-"+str(p.no))]
      }
    }
  }
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献：],size:9pt,step:31.2pt,font:zh,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    slots.bibliography
  }
  if not blind{field([联系方式：],g("contact"),size:9pt,step:14pt)}
}
