#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part",d:"main")
  let field(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:8pt,spacing:8pt)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:8pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let contacts=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a in contacts{details.push("Corresponding author")}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
    }
    let fax=get("correspondence_fax")
    if has(fax){block([*Fax:* #fax])}
    section("Contact details","contact-details")
  }
  let title()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:13pt,weight:"bold",meta.title))}
    block(text(style:"italic",if get("article_type",d:"research")=="review"{[Review]}else{[Research report]}))
    identity()
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{
      let keywords=meta.keywords_list.filter(has).map(k=>k.replace(regex("^."),m=>upper(m.text))).sorted()
      block([*Keywords:* #keywords.join(", ")])
    }
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    title()
    for (label,k) in (("Word count (including title and abstract)","word_count"),("Number of figures","figure_count"),("Number of tables","table_count")){
      if has(get(k)){block([#strong[#label:] #get(k)])}
    }
    s("cover-letter")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<heb-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<heb-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("heb-table-note").update(0)
    {
      show footnote:f=>{
        counter("heb-table-note").step()
        context {
          let mark=numbering("a",counter("heb-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<heb-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<heb-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    show heading.where(level:1):h=>context{block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))}
    s("appendix")
  }
  let content()={s("body");s("figures");s("tables");appendix()}
  let collect(body,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<heb-art>])
      if not source-only and n!=none{block([#f.supplement #n follows the references.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<heb-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<heb-source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<heb-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or present("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure Legends]}
    for (i,x) in rows.enumerate(){
      if not legends{pagebreak(weak:true)}
      if kind==table or legends{
        if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#if kind==table{[Table]}else{[Fig.]}#if x.n!=none{[ #x.n]}.] #if x.title!=none{x.title}])}
      }else if x.n!=none{block([Fig. #x.n])}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if legends or kind==table{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
    if legends{s("figure-legends")}
  }
  let supplement()={
    heading(numbering:none)[Supplementary data]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement-description");s("supplement")
  }
  if mode=="cover"{cover();return}
  if mode=="title"{title();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures","legends"){collect(content(),source-only:true);art(if mode=="tables"{table}else{image},legends:mode=="legends");return}
  title()
  pagebreak(weak:true)
  abstract()
  collect(content())
  if present("supplement-description") or present("supplement"){
    section("Supplementary data","supplement-description",required:true)
    block([Supplementary data accompany the manuscript as separate online material.])
  }
  section("Author contribution statement",field("author-contributions"),required:named and present("body"))
  if named{section("Equal contribution","equal-contribution");section("Acknowledgements","acknowledgements");section("Funding","funding")}
  if present("body") or present(field("conflicts")){
    heading(numbering:none)[Compliance with Ethical Standards]
    section("Conflict of interest",field("conflicts"),required:true)
    section("Ethics approval",field("ethics"))
    section("Informed consent",field("consent"))
  }
  section("Data availability",field("data-availability"))
  references()
  art(table);art(image,legends:true);art(image)
  if mode=="complete"{
    if present("supplement") or present("supplement-description"){pagebreak(weak:true);supplement()}
    if named and present("cover-letter"){pagebreak(weak:true);cover()}
  }else if named and present("cover-letter"){block([The cover letter accompanies the submission separately.])}
}
