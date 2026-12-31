#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("conflicts", "conflicts-blind"), ("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover-letter", "manuscript",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,above:leading,below:leading,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:2).or(heading.where(level:3)):set block(width:100%,above:leading,below:leading,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:4):h=>[#strong[#h.body. ]]
  show heading.where(level:5):h=>[#strong[#emph[#h.body. ]]]
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:leading)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(t,k)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title)=if has(t){
    block(width:100%,above:0pt,below:leading,sticky:true,align(center,strong(t)))
  }
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let ids=aff(a)
      block(width:100%,sticky:true,align(center,a.name))
      if ids.len()>0{block(width:100%,align(center,ids.join("; ")))}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")){
        if has(field){block(width:100%,align(center,field))}
      }
    }
  }
  let private()={
    section("Acknowledgements","acknowledgements")
    if named{section("Author contributions","author-contributions")}
    section("Funding","funding")
    section("Ethics statement","ethics")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,"References")
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[#"Appendix" #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let app-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:app-number)
    set math.equation(numbering:n=>[(#app-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){
      heading[Appendix]
    }
    contents
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none,"Abstract")
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:leading,[#strong("Keywords:") #meta.keywords_list.join(", ")])
    }
  }
  let note-counter=counter("ap-notes")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<ap-note>#super(str(n))]
    }
  }
  let endnotes()=context{
    let entries=query(<ap-note>).map(x=>x.value)
    if entries.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for x in entries{block(width:100%,above:leading,[#x.n. #x.body])}
      s("notes")
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p!=none{
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let num=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:num,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ap-display>]
      block(width:100%,above:6pt,below:6pt,[#f.supplement #num — see the separate page at the end of this manuscript.])
    }
  }
  let record-table(t)=pdf.artifact([
    #metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<ap-display>
    #block(width:100%,above:6pt,below:6pt,[Table — see the separate page at the end of this manuscript.])
  ])
  let table-notes=counter("ap-table-notes")
  let displays()=context{
    for k in (table,image){
      for (index,x) in query(<ap-display>).map(q=>q.value).filter(q=>q.kind==k).enumerate(){
        pagebreak(weak:true)
        if x.title!=none{
          block(width:100%,sticky:true,strong([#if k==table{[Table]}else{[Figure]} #x.n]))
          block(width:100%,sticky:true,emph(x.title))
        }
        if k==table{
          {
            table-notes.update(0)
            show footnote:f=>context{
              table-notes.step()
              context{
                let n=table-notes.get().first()
                [#metadata((owner:index,n:n,body:f.body))<ap-table-note>#super(numbering("a",n))]
              }
            }
            align(center,x.body)
          }
          for t in query(<ap-table-note>).map(v=>v.value).filter(v=>v.owner==index){
            block(width:100%,above:4pt,[#super(numbering("a",t.n)) #t.body])
          }
        }else{align(center,x.body)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  if mode=="title"{
    front-title()
    authors-block()
    private()
    section("Competing interests","conflicts")
    section("Competing interests (identifying information)","conflicts-private")
    if not has(s("conflicts")) and not has(s("conflicts-private")) and g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Competing interests]
      [The author(s) declare none.]
    }
  }else if mode=="replication-package"{
    front-title(t:[Replication package]);s("replication-package")
  }else if mode=="cover-letter"{
    front-title(t:[Cover letter]);authors-block();s("cover-letter");section("Competing interests","conflicts-private")
  }else if mode=="supplement"{
    front-title(t:"Supplementary material")
    s("supplement")
  }else{
    front-title()
    if named{authors-block()}
    abstract()
    {
      show figure.where(kind:image):set figure(alt:"Illustration placed on a separate page at the end of this manuscript")
      show figure.where(kind:table):set figure(alt:"Table placed on a separate page at the end of this manuscript")
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:record-table
      oni-run-in-headings(s("body"))
      s("tables")
      s("figures")
      appendix()
    }
    if named{private()}
    section("Competing interests","conflicts")
    if named{section("Competing interests (cover letter)","conflicts-private")}
    if not has(s("conflicts")) and not has(s("conflicts-private")) and g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Competing interests]
      [The author(s) declare none.]
    }
    section("Data availability","data-availability")
    section("AI declaration","ai-declaration")
    refs()
    endnotes()
    displays()
    if has(s("replication-package")){
      if mode=="review-copy"{section("Replication Package","replication-package")}else{block(above:leading,emph[Replication package statement is entered separately in ScholarOne.])}
    }
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{block(above:leading,emph("Supplementary material is supplied separately."))}
    }
  }
}
