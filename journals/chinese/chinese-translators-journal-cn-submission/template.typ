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
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let au(a,k)=a.at("affiliation_list",default:()).map(u=>if k=="affiliation_en"{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}else{u.name})
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))

  set heading(numbering:"1.1")
  show heading:it=>context{
    let raw=plain(it.body)
    let counts=counter(heading).at(it.location())
    let pre=if it.numbering==none or raw.match(regex("^[0-9]+(?:[.．][0-9]+)*[.．]?[ \u3000]+"))!=none{[]}else{[#numbering(it.numbering,..counts)#h(.65em)]}
    printed(pre+it.body,font:sans,weight:"bold",above:if it.level==1{12pt}else{6pt},below:6pt,keep:true)
  }
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _=>[]
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:(x:4pt,y:3pt),stroke:none)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let header=t.children.first(default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..header.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
  let affiliation-numbers(a)=if units.len() < 2{""}else{au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")}
  let people(english:false)={
    let key=if english{"name_en"}else{"name"}
    let displayed=authors.filter(a=>a.at(key,default:"")!="")
    if displayed.len()>0{
      printed(displayed.map(a=>[#a.at(key)#if affiliation-numbers(a)!=""{super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,below:4pt)
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{displayed.map(a=>{
          let j=au(a,"affiliation").position(x=>x==u)
          if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}
        if v!=none{ printed([#if units.len()>1{[#(i+1). #h(.25em)]}#v],font:if english{latin-serif}else{serif},size:10.5pt,place:center) }
      }
    }
  }

  if named and authors.len()>0{
    printed(meta.title,font:sans,size:16pt,weight:"bold",place:center,above:24pt,below:8pt)
    if get("subtitle")!=""{printed([——#get("subtitle")],place:center,below:8pt)}
    people()
    if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:10pt)}
    people(english:true)
    if get("cover_contact")!=""{printed(get("cover_contact"),size:10.5pt,above:8pt)}
    if get("funding")!=""{printed([基金项目：#get("funding")],size:10.5pt,above:8pt)}
    if has("biography"){printed(slots.biography,size:10.5pt,above:8pt)}
    if has("author-note"){printed(slots.at("author-note"),size:10.5pt,above:8pt)}
    if has("acknowledgements"){printed(slots.acknowledgements,size:10.5pt,above:8pt)}
    pagebreak(weak:true)
  }
  printed(meta.title,font:sans,size:16pt,weight:"bold",place:center,below:6pt,keep:true)
  if get("subtitle")!=""{printed([——#get("subtitle")],place:center,below:4pt)}
  if has("abstract"){printed([*摘要：*#slots.abstract],size:12pt,above:6pt)}
  if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:12pt,below:6pt)}
  if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,place:center)}
  if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,above:4pt)}
  if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,below:6pt)}
  let notes=<ctj-note>
  let ctr=counter("ctj-note")
  let with-notes(body)={
    show footnote:f=>context{
      ctr.step()
      context{
        let n=ctr.get().first()
        [#metadata((n:n,body:f.body))#notes#metadata(n)#label("ctj-mark-"+str(n))#link(label("ctj-note-"+str(n)),super(str(n)))]
      }
    }
    body
  }
  with-notes(slots.body)
  if has("appendix"){{
      let ap-content=slots.appendix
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
        with-notes(run.join())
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
  if has("research-materials"){printed([研究材料],font:sans,weight:"bold",above:6pt,keep:true);with-notes(slots.at("research-materials"))}
  context{
    let items=query(notes).map(e=>e.value)
    if items.len()>0 or has("notes"){
      printed([注释],font:sans,weight:"bold",above:6pt,below:4pt,keep:true)
      for it in items{
        printed([#link(label("ctj-mark-"+str(it.n)),str(it.n))#h(.65em)#it.body#label("ctj-note-"+str(it.n))],size:10.5pt)
      }
      if has("notes"){slots.notes}
    }
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    printed([参考文献],font:sans,weight:"bold",above:8pt,below:4pt,keep:true)
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5pt,entry-spacing:5pt)
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:10.5pt,leading:5pt,entry-spacing:5pt)
    }else{
      let entries=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index)).enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]],))
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5pt,entry-spacing:5pt)
    }
  }
}
