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
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:15.6pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let contacts=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","location","address","present_address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a in contacts{details.push("Corresponding author")}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
    }
    if has(get("correspondence_fax")){block([*Fax:* #get("correspondence_fax")])}
    section("Contact details","contact-details")
  }
  let title()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:13pt,weight:"bold",meta.title))}
    let kind=(article:"Original research",data:"Data compilation",characterisation:"Characterisation",review:"Review")
    block(text(style:"italic",kind.at(get("article_type",d:"article"),default:"Original research")))
    identity()
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{
      let keywords=meta.keywords_list.filter(has)
      block([*Keywords:* #keywords.join(", ")])
    }
  }
  let declarations()={
    if named and (present("acknowledgements") or present("funding")){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if present("funding"){block([*Funding:* #s("funding")])}
    }
    section("Data availability statement",field("data-availability"),required:present("body"))
    section("Conflict of interest",field("conflicts"))
    section("Author contributions",field("author-contributions"))
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    title()
    s("cover-letter")
  }
  let graphical()={
    heading(numbering:none)[Graphical table of contents]
    if has(meta.title){block(strong(meta.title))}
    if named{
      let contacts=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      block(people.map(a=>[#a.name#if a in contacts{super("*")}]).join(", "))
    }
    {
      show figure.where(kind:image):f=>f.body
      s("graphical-abstract")
    }
    s("graphical-summary")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<ggr-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ggr-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("ggr-table-note").update(0)
    {
      show footnote:f=>{
        counter("ggr-table-note").step()
        context {
          let mark=numbering("a",counter("ggr-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ggr-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<ggr-table-note>).filter(m=>m.value.owner==owner){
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
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<ggr-art>])
      if not source-only and n!=none{block([Insert #f.supplement #n here.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ggr-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ggr-source-note>])}
      body
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<ggr-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or (kind==image and present("figure-legends"))){heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,x) in rows.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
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
    if legends and kind==image{s("figure-legends")}
  }
  let supplement()={
    heading(numbering:none)[Supplementary data]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement-description");s("supplement")
  }
  if mode=="cover"{cover();return}
  if mode=="title"{title();abstract();section("Data availability statement",field("data-availability"));return}
  if mode=="graphical"{graphical();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures","legends"){
    show footnote.entry:none
    collect(content(),source-only:true)
    art(if mode=="tables"{table}else{image},legends:mode=="legends")
    return
  }
  title()
  abstract()
  collect({
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ggr-source-note>]);[#h(.2em);(#f.body)]}
    s("body")
    s("tables")
    s("figures")
    appendix()
  })
  declarations()
  references()
  art(table,legends:true)
  art(image,legends:true)
  let supp=present("supplement-description") or present("supplement")
  let ga=present("graphical-abstract") or present("graphical-summary")
  if mode=="complete"{
    art(table)
    art(image)
    if supp{pagebreak(weak:true);supplement()}
    if ga{pagebreak(weak:true);graphical()}
    if named and (present("cover-letter")){pagebreak(weak:true);cover()}
  }else{
    if supp{block([Supporting information is supplied separately.])}
    if ga{block([The graphical abstract accompanies the submission separately.])}
    if named and (present("cover-letter")){block([Cover letter accompanies the submission separately.])}
  }
}
