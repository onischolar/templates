#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(if meta.is_blind and k in ("funding","conflicts"){k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let person(x)=if has(x.at("name_en",default:"")){x.name_en}else{x.name}
  let org-name(v)=if has(v.at("name_en",default:"")){v.name_en}else{v.name}
  let units(x)=x.at("affiliation_list",default:()).filter(v=>has(org-name(v)))
  let orgs=a.map(units).flatten().dedup(key:v=>org-name(v))
  let marks(x)=units(x).map(v=>str(orgs.position(u=>org-name(u)==org-name(v))+1)).join(",")
  set document(title:meta.title,author:a.map(person))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  let fs=if g("body_font_size",d:"12")=="10"{10pt}else{12pt}
  let lead=if g("double_spacing",d:false){fs*1.3}else{fs*.725}
  set text(font:latin-serif,size:fs,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:fs,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10pt)
  show table:set text(size:fs,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:fs*.15,spacing:fs*.15)
  // Keep the native academic three-line table (top, header boundary, and bottom); no table reconstruction.
  show footnote.entry:set text(size:9pt)
  let title()=block(width:100%,below:8pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:6pt,hanging-indent:fs)}else{s("bib_manual")}
  }
  let contact()=if not meta.is_blind{
    for x in a.filter(v=>v.at("corresponding",default:false)){
      block(width:100%,[#strong[Corresponding author:] #person(x)#if has(x.at("email",default:"")){[; #x.email]}])
      if has(x.at("address",default:"")){block(width:100%,x.address)}
      let phone=x.at("phone",default:x.at("telephone",default:""))
      if has(phone){block(width:100%,[#strong[Telephone:] #phone])}
      let fax=x.at("fax",default:"")
      if has(fax){block(width:100%,[#strong[Fax:] #fax])}
    }
    if has(g("correspondence_address")){block(width:100%,[#strong[Correspondence address:] #g("correspondence_address")])}
    if has(g("correspondence_phone")){block(width:100%,[#strong[Telephone:] #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block(width:100%,[#strong[Fax:] #g("correspondence_fax")])}
    sec("contact-details",[Correspondence])
  }
  let front(cover:false)={
    title()
    if a.len()>0{
      block(width:100%,below:8pt,align(center,a.map(x=>[#person(x)#if x.at("corresponding",default:false){super("*")}#if has(marks(x)){super(marks(x))}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", ")))
      for (i,v) in orgs.enumerate(){block(width:100%,align(center,[#(i+1) #org-name(v)]))}
      contact()
    }
    if not cover and has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
  }
  let cover()=if not meta.is_blind{
    set par.line(numbering:none)
    front(cover:true)
    sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested reviewers])
  }
  let acknowledgements()={
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("funding")) or has(s("conflicts")){
      heading(level:1,numbering:none,outlined:false)[Acknowledgements]
      if not meta.is_blind{s("acknowledgements")}
      if has(s("funding")){block(width:100%,[#strong[Funding:] #s("funding")])}
      if has(s("conflicts")){block(width:100%,[#strong[Conflicts of interest:] #s("conflicts")])}
    }
  }
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..args)=>{
      let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A1",..n)}
    })
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading(level:1,numbering:none)[Appendix A];counter(heading).update(1)}
    ap
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{front();return}
  if part=="figures"{
    set page(numbering:none);set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(s("appendix"))
    context for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body)
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,[#x.supplement #x.n #if x.title!=none{x.title}])}
      if x.note!=none{x.note};x.footnotes
    }
    return
  }
  if part=="supplement"{title();sec("supplement",[Supplementary material]);if has(s("supplement")){bib()};return}
  if part in ("main","complete"){
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if g("line_numbers",d:true)
    front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    sec("nomenclature",[Nomenclature])
    s("body");s("figures");s("tables")
    acknowledgements();appendix();bib();sec("figure-legends",[Figure captions])
    if part=="complete"{
      if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
      if not meta.is_blind and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);cover()}
    }
  }
}
