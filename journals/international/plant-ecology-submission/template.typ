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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14.3pt,spacing:14.3pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:14.3pt,below:14.3pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:14.3pt,spacing:14.3pt)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
  show table:set text(size:10pt)
  show table.cell:set par(leading:13pt,spacing:13pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let contacts=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("note",default:"")){footnote(numbering:_=>"")[#a.note]}#if has(a.at("present_address",default:"")){footnote(numbering:_=>"")[Present address: #a.present_address]}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a in contacts{details.push("Corresponding author")}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
    }
    section("Contact details","contact-details")
  }
  let title()={
    block([*Word count:* #get("word_count")])
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:13pt,weight:"bold",meta.title))}
    block(text(style:"italic",(research:[Original Research],short:[Short Communication],review:[Invited Review Article],letter:[Letter to the Editor]).at(kind,default:[Original Research])))
    identity()
    if named{section("Acknowledgments","acknowledgements")}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{
      let keywords=meta.keywords_list.filter(has)
      block([*Keywords:* #keywords.join(", ")])
    }
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    if has(meta.title){block(meta.title)}
    s("cover-letter")
    for (l,k) in (("Competing interests","cover-conflicts"),("All authors' approval","cover-approval"),("Originality and submission status","cover-originality"),("Preprint information","cover-preprint"),("Previous submissions","cover-history"),("Responses to prior review","cover-response")){
      section(l,k)
    }
  }
  let has-cover=("cover-letter","cover-conflicts","cover-approval","cover-originality","cover-preprint","cover-history","cover-response").any(present)
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<plant-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<plant-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("plant-table-note").update(0)
    {
      show footnote:f=>{
        counter("plant-table-note").step()
        context {
          let mark=numbering("a",counter("plant-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<plant-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<plant-table-note>).filter(m=>m.value.owner==owner){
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
  let content()={oni-run-in-headings(with-ai,levels:(4,5,6));s("figures");s("tables");appendix()}
  let collect(body,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<plant-art>])
      if not source-only and n!=none{block([#f.supplement #n follows the references.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<plant-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<plant-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<plant-source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<plant-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or present("figure-legends")){pagebreak(weak:true);heading(numbering:none)[List of Captions]}
    for (i,x) in rows.enumerate(){
      if not legends{pagebreak(weak:true)}
      let caption()=if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#if kind==table{[Table]}else{[Fig.]}#if x.n!=none{[ #x.n]}] #if x.title!=none{x.title}])}
      let notes()={
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
      if legends{caption();notes()}
      else if kind==table{table-body({caption();x.body;notes()})}
      else{
        if x.n!=none{block([Fig. #x.n])}
        align(center,x.body)
      }
    }
    if legends{s("figure-legends")}
  }
  let supplement(include-description:true)={
    heading(numbering:none)[Supplementary data]
    if mode=="supplement"{block([Plant Ecology]);if has(meta.title){block(meta.title)};identity()}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    if include-description{s("supplement-description")};s("supplement")
  }
  if mode=="cover"{cover();return}
  if mode=="title"{title();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures","legends"){collect(content(),source-only:true);art(if mode=="tables"{table}else{image},legends:mode=="legends");return}
  title()
  abstract()
  counter(footnote).update(0)
  collect(content())
  if present("supplement-description") or present("supplement"){
    section("Supplementary data","supplement-description",required:true)
    block([Supplementary data accompany the manuscript as separate online material.])
  }
  references()
  if present("body") or ("funding","conflicts","author-contributions","data-availability","ethics","consent","materials-availability","code-availability").any(k=>present(field(k))){
    heading(numbering:none)[Statements and Declarations]
    for (l,k,required) in (("Funding","funding",true),("Competing Interests","conflicts",true),("Author Contributions","author-contributions",false),("Data Availability","data-availability",kind in ("research","short")),("Ethics approval","ethics",false),("Consent","consent",false),("Materials availability","materials-availability",false),("Code availability","code-availability",false)){
      section(l,field(k),required:required)
    }
  }
  art(table);art(image,legends:true);art(image)
  if mode=="complete"{
    if present("supplement") or present("supplement-description"){pagebreak(weak:true);supplement(include-description:false)}
    if named and has-cover{pagebreak(weak:true);cover()}
  }else if named and has-cover{block([The cover letter accompanies the submission separately.])}
}
