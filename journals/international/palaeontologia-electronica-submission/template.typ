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
  let kind=get("article_type",d:"research")
  let field(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:1em)
  set heading(numbering:none)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","complete")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:3):h=>[#strong(h.body). ]
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt,align:left+top)
  show table:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let contacts=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("note",default:"")){[ (#a.note)]}#if has(a.at("present_address",default:"")){[ (Present address: #a.present_address)]}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a in contacts{details.push("Corresponding author")}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
    }
    section("Contact details","contact-details")
  }
  let title(include-declarations:true)={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"regular",meta.title))}
    if has(get("short_title")) and mode in ("final","complete","title"){block([Short title: #get("short_title")])}
    block(text(style:"italic",(research:[Regular article],commentary:[Commentary],editorial:[Editorial],book-review:[Book review]).at(kind,default:[Regular article])))
    identity()
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
    if named and mode in ("final","complete","title") and has(get("copyright_choice")){block([Copyright: #get("copyright_choice")])}
    if named and mode in ("final","complete","title") and has(get("registration")){block([Registration: #get("registration")])}
    if include-declarations{
      for (l,k) in (("Conflict of interest","conflicts"),("Data availability","data-availability"),("Ethics approval","ethics"),("Consent","consent"),("Author contributions","author-contributions"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Permissions","permissions"),("Trial registration","trial-registration")){
        section(l,field(k))
      }
    }
  }
  let abstract()={
    if present("abstract"){block(width:100%,sticky:true,strong[ABSTRACT]);s("abstract")}
    section("Translated abstracts","translated-abstracts")
    section("Plain language summary","plain-language-summary",required:kind=="research" and present("body"))
  }
  let bios()=if named{
    section("Author biographies","author-biographies")
    s("author-photos")
  }
  let cover()=if named{section("Cover letter","cover-letter")}
  let has-cover=present("cover-letter")
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<pe-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<pe-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("pe-table-note").update(0)
    {
      show footnote:f=>{
        counter("pe-table-note").step()
        context {
          let mark=numbering("a",counter("pe-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<pe-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<pe-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Appendix])
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    show heading.where(level:1):h=>context{block(width:100%,sticky:true,strong([Appendix #numbering("1",counter(heading).at(h.location()).first()): #h.body]))}
    s("appendix")
  }
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(n=>n.func()==heading and n.at("depth",default:1)==1 and lower(number-text(n.body)) in ("methods","materials and methods","methods and materials","methodology"))
  let with-ai={
    if method!=none and present(field("ai-declaration")){
      let next=nodes.slice(method+1).position(n=>n.func()==heading and n.at("depth",default:1)==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      section("AI use declaration",field("ai-declaration"))
      nodes.slice(stop).join()
    }else{body;section("AI use declaration",field("ai-declaration"))}
  }
  let content()={
    {
      show footnote:f=>if mode=="complete"{f}else{[(#f.body)]}
      oni-run-in-headings(with-ai,levels:(3,4,5,6))
    }
    s("figures");s("tables")
  }
  let collect(body,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<pe-art>])
      if not source-only and n!=none{block([#f.supplement #n #if mode=="final"{[is supplied separately.]}else{[follows the references.]}])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<pe-art>])
      if not source-only and mode=="final"{block([A table is supplied separately.])}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<pe-art>])
      if not source-only{block(if mode=="final"{[An image is supplied separately.]}else{[An image follows the references.]})}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<pe-source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<pe-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or (kind==image and present("figure-legends"))){pagebreak(weak:true);heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,x) in rows.enumerate(){
      if not legends{pagebreak(weak:true)}
      let caption()=if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#if kind==table{[Table]}else{[Fig.]}#if x.n!=none{[ #x.n]}] #if x.title!=none{x.title}])}
      let notes()={
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
      if legends{caption();if kind==image{notes()}}
      else if kind==table{table-body({if mode=="tables"{caption()}else if x.n!=none{block([Table #x.n])};x.body;notes()})}
      else{
        if x.n!=none{block([Fig. #x.n])}
        align(center,x.body)
      }
    }
    if legends and kind==image{s("figure-legends")}
  }
  let supplement(include-description:true)={
    heading(numbering:none)[Supplementary data]
    if mode=="supplement"{block([Palaeontologia Electronica]);title(include-declarations:false)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    if include-description{s("supplement-description")};s("supplement")
  }
  if mode=="cover"{cover();return}
  if mode=="title"{title();return}
  if mode=="author-information"{if named{title(include-declarations:false)};return}
  if mode=="biographies"{bios();return}
  if mode=="appendix-only"{title(include-declarations:false);appendix();references();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures","legends"){collect(content(),source-only:true);art(if mode=="tables"{table}else{image},legends:mode=="legends");return}
  title()
  if present("abstract") or present("plain-language-summary") or present("translated-abstracts"){pagebreak(weak:true);abstract()}
  if present("body") or present("tables") or present("figures"){pagebreak(weak:true)}
  counter(footnote).update(0)
  collect(content())
  if named and (present("acknowledgements") or present("funding")){
    pagebreak(weak:true)
    heading(numbering:none)[Acknowledgements]
    s("acknowledgements")
    if present("funding"){parbreak();s("funding")}
  }
  if present("bibliography") or present("bib_manual"){pagebreak(weak:true);references()}
  art(image,legends:true)
  art(table,legends:true)
  if mode!="final"{art(image);art(table)}
  if present("appendix"){
    if mode=="final"{block([Appendices are supplied separately.])}
    else{pagebreak(weak:true);appendix()}
  }
  if present("supplement-description") or present("supplement"){
    section("Supporting information","supplement-description")
    if mode=="complete"{pagebreak(weak:true);supplement(include-description:false)}
    else{block([Supporting information is supplied separately.])}
  }
  if named and (present("author-biographies") or present("author-photos")){
    if mode=="complete"{pagebreak(weak:true);bios()}
    else{block([Author biographies and portraits are supplied separately.])}
  }
  if mode=="complete" and named and has-cover{pagebreak(weak:true);cover()}
}
