#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let mode=get("document_part",d:"main")
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and (title==none or a!=number-text(title))).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:4pt,align(left,p.note))}
    p.footnotes
  }
  show:oni-academic-defaults
  show:oni-figures.with(layout:alt-layout)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:9.5pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.3pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(size:9.5pt,style:"italic")
  show heading.where(level:3):set text(size:9.5pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:9.5pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:9.5pt,weight:"regular",style:"italic")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:7pt,below:7pt)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(k,t,required:false)=if present(k) or required{heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let identity()=if named{
    let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
    let units(a)=a.at("affiliation_list",default:()).map(unit).filter(has).dedup()
    let all-units=authors.map(units).flatten().dedup()
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if authors.len()>0{
      block(width:100%,below:6pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(","))}#if a in contacts{super("*")}]).join(", "))
      for (i,u) in all-units.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        let vals=("department","location","address","present_address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if vals.len()>0 or a in contacts{block([#a.name#if a in contacts{[ (Corresponding author)]}#if vals.len()>0{[: #vals.join("; ")]}])}
      }
    }
    if has(get("correspondence_address")){block([*Correspondence address:* #get("correspondence_address")])}
    section("contact-details",[Contact details])
  }
  let title()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
    identity()
  }
  let selected-type=get("article_type",d:"Article")
  let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let acknowledgement()={
    if named and present("acknowledgements"){section("acknowledgements",[Acknowledgments])}
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    title()
    if named{
      block([*Article type:* #selected-type])
      s("cover-letter")
      section("ai-declaration",[AI disclosure])
    }
  }
  let graphical()={
    heading(numbering:none)[Graphical abstract]
    {
      show figure.where(kind:image):f=>f.body
      s("graphical-abstract")
    }
  }
  let biography()=if named{
    heading(numbering:none)[Author photograph and biography]
    {
      show figure.where(kind:image):f=>f.body
      s("author-photo")
    }
    s("biography")
  }
  let support()={
    heading(numbering:none)[Supplementary material]
    counter(heading).update(0)
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    s("supplement")
    s("supporting-information")
    s("supplement-description")
    if present("appendix"){
      let ap=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(ap.len()).filter(i=>ap.at(i).func()==heading and ap.at(i).depth==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
          show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading[Appendix]}
          ap.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:ap.len())).join()
        }
      }
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:9.5pt,leading:3.3pt,entry-spacing:5pt)}
    else{s("bib_manual")}
  }
  let collect(body)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body}))<bcsj-art>])
    }
    show selector(table).or(figure.where(kind:table)).or(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<bcsj-source-note>])}
    pdf.artifact(body)
  }
  show footnote.entry:e=>context{if not query(<bcsj-source-note>).any(m=>m.value==e.note.location()){e}}
  let art()=context for (i,x) in query(<bcsj-art>).map(m=>m.value).enumerate(){
    if i>0{pagebreak(weak:true)}
    if x.n!=none{block([Figure #x.n])}
    align(center,x.body)
  }
  if mode=="title-page"{title();return}
  if mode=="cover"{if named{cover()};return}
  if mode=="graphical"{graphical();return}
  if mode=="biography"{biography();return}
  if mode=="supplement"{support();refs();return}
  if mode=="figures"{collect({s("body");s("figures");s("tables")});art();return}
  title()
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let mi=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","experimental","methodology"))
  let stop=if mi==none{none}else{let next=nodes.slice(mi+1).position(n=>n.func()==heading and n.depth==1);if next==none{nodes.len()}else{mi+1+next}}
  for (i,n) in nodes.enumerate(){if present(ai-key) and stop!=none and i==stop{section(ai-key,[AI disclosure])};n}
  if present(ai-key) and stop==nodes.len(){section(ai-key,[AI disclosure])}
  s("tables");s("figures")
  section("figure-legends",[Additional figure legends])
  if present(ai-key) and stop==none{
    heading(numbering:none)[Acknowledgments]
    if named{s("acknowledgements");parbreak()}
    section(ai-key,[AI disclosure])
  }else{acknowledgement()}
  if named{section("funding",[Funding])}
  section(if named{"competing-interests"}else{"competing-interests-blind"},[Conflicts of interest],required:present("body"))
  section(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
  if named{section("author-contributions",[Author contributions])}
  refs()
  let supp=present("supplement") or present("supporting-information") or present("supplement-description") or present("appendix")
  if mode=="complete"{
    if supp{pagebreak(weak:true);support()}
    if present("graphical-abstract"){pagebreak(weak:true);graphical()}
    if named and (present("biography") or present("author-photo")){pagebreak(weak:true);biography()}
    if named and present("cover-letter"){pagebreak(weak:true);cover()}
  }else{
    if supp{block([Supplementary material is supplied separately.])}
    if present("graphical-abstract"){block([Graphical abstract is supplied separately.])}
    if named and (present("biography") or present("author-photo")){block([Author photograph and biography are supplied separately.])}
    if named and present("cover-letter"){block([Cover letter is supplied separately.])}
  }
}
