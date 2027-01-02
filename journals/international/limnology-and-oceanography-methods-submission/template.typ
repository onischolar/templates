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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","revised","complete","legends")
  show figure.where(kind:table):set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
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
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"bold",meta.title))}
    identity()
    if has(get("running_head")){block([*Running head:* #get("running_head")])}
    if meta.keywords_list.len()>0{
      let keywords=meta.keywords_list.filter(has)
      block([*Keywords:* #keywords.join(", ")])
    }
  }
  let abstract()=section("Abstract","abstract")
  let cover()=if named{
    section("Cover letter","cover-letter")
  }
  let has-cover=present("cover-letter")
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote:f=>context{pdf.artifact([#metadata(f.location())<lom-source-note>]);[#h(.2em);(#f.body)]}
  show footnote.entry:e=>context{
    if not query(<lom-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<lom-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("lom-table-note").update(0)
    {
      show footnote:f=>{
        counter("lom-table-note").step()
        context {
          let mark=numbering("a",counter("lom-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<lom-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<lom-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    let caption={p.words;p.captions}
    let contents={
      if p.above{caption;v(5pt,weak:true)}
      p.body
      if not p.above{v(5pt,weak:true);caption}
      if p.note!=none{block(p.note)}
    }
    if p.kind==table{table-body(contents)}else{contents;p.footnotes}
  })
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    show heading.where(level:1):h=>context{block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))}
    s("appendix")
  }
  let content()={oni-run-in-headings(s("body"),levels:(4,5,6));s("figures");s("tables");appendix()}
  let collect(body,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<lom-art>])
      if not source-only{block([#f.supplement#if n!=none{[ #n]} is supplied in a separate #if f.kind==table{[table file.]}else{[artwork file.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<lom-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<lom-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<lom-source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<lom-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or present("figure-legends")){if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure Legends]}
    for (i,x) in rows.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      let caption()=if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#if kind==table{[Table]}else{[Fig.]}#if x.n!=none{[ #x.n]}] #if x.title!=none{x.title}])}
      let notes()={
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
      if legends{caption();notes()}
      else if kind==table{caption();table-body(x.body);notes()}
      else{
        if x.n!=none{block([Fig. #x.n])}
        align(center,x.body)
      }
    }
    if legends{s("figure-legends")}
  }
  let supplement(include-description:true)={
    heading(numbering:none)[Supplementary data]
    if mode=="supplement"{block([Limnology and Oceanography: Methods]);if has(meta.title){block(meta.title)};identity()}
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
  if has(s("body")) or present("abstract"){pagebreak(weak:true)}
  abstract()
  counter(footnote).update(0)
  if mode=="revised"{collect(content())}else{content()}
  references()
  if (named and present("acknowledgements")) or ("funding","conflicts","author-contributions","data-availability").any(k=>present(field(k))){
    pagebreak(weak:true)
    heading(numbering:none)[Acknowledgments]
    if named{s("acknowledgements")}
    for (l,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability")){
      section(l,field(k))
    }
  }
  if mode=="revised"{art(image,legends:true)}
  else if present("figure-legends"){pagebreak(weak:true);section("Figure Legends","figure-legends")}
  if present("supplement") or present("supplement-description"){
    pagebreak(weak:true);supplement()
  }
  if mode=="complete" and named and has-cover{pagebreak(weak:true);cover()}
}
