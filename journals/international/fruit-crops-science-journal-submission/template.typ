#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let local-note=counter("local-table-note")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{
    if not query(<local-note-origin>).any(m=>m.value==e.note.location()){e}
  }
  show: oni-figures.with(layout:p=>context{
    if p.number==none{oni-figure-layout(p)}
    else{
      let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt,align(left,text(size:10pt,weight:"regular")[#p.number. #if p.title!=none{p.title}]))
      let titles={p.words;cap;if p.translated!=none{block(width:100%,p.translated)}}
      if p.kind==table{
        titles
        let origin=here()
        local-note.update(0)
        {
          show footnote:f=>context{
            local-note.step()
            context{
              let n=local-note.get().first()
              pdf.artifact([#metadata(f.location())<local-note-origin>])
              pdf.artifact([#metadata((origin:origin,n:n,body:f.body))<local-table-note>])
              super(str(n))
            }
          }
          p.body
        }
        for m in query(<local-table-note>).map(x=>x.value).filter(x=>x.origin==origin){
          block(width:100%,align(left,text(size:9pt)[#super(str(m.n)) #m.body]))
        }
      }else{p.body;titles}
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
      p.footnotes
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let numbered=g("line_numbers",d:"on")=="on" and mode in ("main","complete")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,lang:meta.lang_code,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:.5cm)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:5pt) if numbered
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:4pt)
  show table:set par.line(numbering:none)
  show table.cell:set text(size:10pt)
  show table.cell:c=>{
    let b=c.body
    if c.align==left+top and b.func()==text and b.text.match(regex("^[+-]?[0-9]+([.,][0-9]+)?%?$"))!=none{
      let f=c.fields()
      let _=f.remove("body")
      table.cell(..f,align(right,b))
    }else{c}
  }
  show table.cell:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<agri-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<agri-inline-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }
  let notice(t)=block(width:100%,text(style:"italic",t))
  let title-page()={
    block(width:100%,sticky:true,align(center,text(weight:"bold",size:12pt,meta.title)))
    if named{
      let un(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let units=authors.map(un).flatten().dedup()
      block(width:100%,align(center,text(size:12pt)[#for (i,a) in authors.enumerate(){
        if i>0{[; ]}
        strong(a.name)
        let marks=un(a).map(u=>str(units.position(x=>x==u)+1))
        if marks.len()>0{super(marks.join(","))}
        if a.at("corresponding",default:false){[\*]}
      }]))
      for (i,u) in units.enumerate(){
        block(width:100%,text(size:12pt)[#super(str(i+1)) #u#let contacts=authors.filter(a=>u in un(a)).map(a=>a.at("email",default:"")).filter(has);#if contacts.len()>0{[, #contacts.join("; ")]}])
      }
      for a in authors{
        if un(a).len()==0 and has(a.at("email",default:"")){block(text(size:12pt,a.email))}
        if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(text(size:12pt)[*Corresponding author:* #a.email])}
        if has(a.at("orcid",default:"")){block(text(size:12pt)[#a.name — ORCID: #a.orcid])}
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    title-page()
    if has(g("article_type")){block([*Article type:* #g("article_type")])}
    if named{
      section("cover-letter",[Statement of relevance and originality])
      section("originality",[Originality declaration])
      section("author-approval",[Author approval])
      section("suggested-reviewers",[Suggested reviewers])
    }
  }
  if mode=="cover"{cover();return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplementary");appendix();refs();return}
  
  title-page()
  if has(s("abstract")){block(width:100%,align(left,strong[Abstract]));s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%)[*Index terms:* #meta.keywords_list.join(", ")]}
  if has(g("title_pt")){block(width:100%,align(center,strong(g("title_pt"))))}
  if has(s("abstract-pt")){block(width:100%,align(left,strong[Resumo]));s("abstract-pt")}
  if has(g("keywords_pt")){block(width:100%)[*Termos para indexação:* #g("keywords_pt")]}
  {
    set par(first-line-indent:(amount:.5cm,all:true))
    show heading.where(level:1):h=>if g("article_type")=="Scientific Communication" and h.body in ([Introduction],[INTRODUCTION],[Material and Methods],[MATERIAL AND METHODS],[Results and Discussion],[RESULTS AND DISCUSSION],[Conclusions],[CONCLUSIONS]){[]}else{upper(h)}
    inline-artwork(s("body"))
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgments];s("acknowledgements");s("funding")}
  section(if named{"ethics"}else{"anonymous-ethics"},[Ethics approval])
  let contribution=s(if named{"author-contributions"}else{"anonymous-author-contributions"})
  if has(contribution) or has(s("body")){heading(numbering:none)[Author contributions];if has(contribution){contribution}else{[Statement not provided.]}}
  section(if named{"competing-interests"}else{"anonymous-competing-interests"},[Conflict of interest])
  section(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  section(if named{"ai-use"}else{"anonymous-ai-declaration"},[Use of artificial intelligence])
  if has(s("supplementary")) and mode!="complete"{notice([Select Supplementary material to export the additional material.])}
  refs()
  
  appendix()
  if mode=="complete"{section("supplementary",[Supplementary material]);if named and ("cover-letter","originality","author-approval","suggested-reviewers").any(k=>has(s(k))){pagebreak(weak:true);cover()}}
  else if named and ("cover-letter","originality","author-approval","suggested-reviewers").any(k=>has(s(k))){notice([The submission letter and author declarations are available in the Cover letter export.])}
}
