#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(size:13pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading:set par(justify:false,first-line-indent:0pt)
  set table(inset:4pt,align:left+top)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set math.equation(numbering:"(1)")
  let title()=block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))
  let sec(label,k,level:2,italic:false)=if present(k){heading(level:level,numbering:none,if italic{text(size:12pt,style:"italic",label)}else{label});s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let identity()=if named{
    let primary=people.find(a=>a.at("corresponding",default:false))
    if primary==none{primary=people.find(a=>has(a.at("email",default:"")))}
    let ordered=if primary==none{people}else{(primary,)+people.filter(a=>a!=primary)}
    if ordered.len()>0{
      heading(level:2)[Paper Authors]
      for (i,a) in ordered.enumerate(){block([#(i+1). #a.name])}
      heading(level:2)[Paper Author Roles and Affiliations]
      for (i,a) in ordered.enumerate(){
        let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
        let details=("department","address","location","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
        block([#(i+1). #a.name#if units.len()>0{[, #units.join("; ")]}#if details.len()>0{[, #details.join("; ")]}#if a==primary{[ (corresponding author)]}])
      }
    }
    if present("author-roles"){s("author-roles")}
    sec("Contact details","contact-details");sec("Author note","author-note")
  }
  let abstract()={sec("Abstract","abstract");if meta.keywords_list.len()>0{heading(level:2)[Keywords];block(meta.keywords_list.join("; "))}}
  let notes=counter("joad-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:none
  show footnote:f=>context{
    notes.step()
    context{let n=notes.get().first();[#metadata((n:n,body:f.body))<joad-note>#link(label("joad-note-"+str(n)),super(str(n)))]}
  }
  let print-notes()=context{
    let rows=query(<joad-note>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for n in rows{block([#metadata(none)#label("joad-note-"+str(n.n))#super(str(n.n)) #n.body])}
      s("notes")
    }
  }
  let alts(x)={
    if x==none{return ()}
    if x.func()==image{return (x.at("alt",default:none),)}
    let c=x.at("children",default:())
    if x.has("body"){c.push(x.body)}
    c.map(alts).flatten()
  }
  let descriptions(x,t)=alts(x).filter(a=>has(a) and a!=number-text(t) and a!="Description not supplied.").dedup()
  let art-capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Illustration supplied separately")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let b=if p==none{f.body}else{p.body}
        let t=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,body:b,title:t,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(b,t)))<joad-art>])
        if not only{block([Figure #n: #t]);if p!=none{if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes};let a=descriptions(b,t);block([*Alt text:* #if a.len()>0{a.join("; ")}else{[Alternative description is required, distinct from the caption.]}]);block([Original illustration supplied separately.])}
      }else if not only{f}
    }
    show image:i=>{
      let a=descriptions(i,none)
      pdf.artifact([#metadata((n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:a))<joad-art>])
      if not only{block([Uncaptioned illustration supplied separately.]);block([*Alt text:* #if a.len()>0{a.join("; ")}else{[Alternative description is required.]}])}
    }
    if only{
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:none
      pdf.artifact(content)
    }else{content}
  }
  let replay()=context{
    for (i,r) in query(<joad-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n==none{align(center,r.body)}else{
        set figure(numbering:_=>r.n,alt:if r.alt.len()>0{r.alt.join("; ")}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let split-body()={
    let bins=(overview:(),methods:(),dataset:(),reuse:())
    let active="overview"
    if present("body"){
      let body=s("body")
      for p in body.at("children",default:(body,)){
        let h=if p.func()==heading and p.at("depth",default:1)==1{lower(number-text(p.body)).replace(regex("^\\(?[1-4]\\)?[. ]+"),"")}else{""}
        let key=if h in ("overview",){"overview"}else if h in ("method","methods"){"methods"}else if h=="dataset description"{"dataset"}else if h=="reuse potential"{"reuse"}else{none}
        if key!=none{active=key}else{let a=bins.at(active);a.push(p);bins.insert(active,a)}
      }
    }
    bins
  }
  let groups()={
    let b=split-body()
    sec("Context","context");sec("Spatial coverage","spatial-coverage",italic:true);sec("Temporal coverage","temporal-coverage",italic:true)
    b.overview.join()
    let method=(("Steps","steps"),("Sampling strategy","sampling-strategy"),("Quality Control","quality-control"),("Constraints","constraints"))
    if b.methods.len()>0 or method.any(x=>present(x.last())){heading[(2) Methods];for (t,k) in method{sec(t,k,italic:true)};b.methods.join()}
    let data=(("Object name","object-name"),("Data type","data-type"),("Format names and versions","format-versions"),("Creation dates","creation-dates"),("Dataset Creators",safe("dataset-creators")),("Language","dataset-language"),("License","license"),("Repository location",safe("repository-location")),("Publication date","publication-date"))
    if b.dataset.len()>0 or data.any(x=>present(x.last())){heading[(3) Dataset description];for (t,k) in data{sec(t,k,italic:true)};b.dataset.join()}
    if b.reuse.len()>0 or present("reuse-potential"){heading[(4) Reuse potential];s("reuse-potential");parbreak();b.reuse.join()}
  }
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix");if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};c
  }}
  let contents()={abstract();groups();s("figures");s("tables");appendix()}
  let statements()={
    if named{sec("Acknowledgements","acknowledgements",level:1);sec("Funding statement","funding",level:1)}
    heading[Ethics statement];s(safe("ethics"))
    heading[Competing interests]
    if present(safe("conflicts")){s(safe("conflicts"))}else if g("no_conflicts",d:false){[The authors declare that they have no competing interests.]}
    heading[Authors' contributions];s(safe("author-contributions"))
    sec("Data availability",safe("data-availability"),level:1)
    sec("Permissions",safe("permissions"),level:1);sec("AI disclosure",safe("ai-use"),level:1)
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:12pt,hanging-indent:21.3pt)}else{s("bib_manual")}
  }
  if mode=="figures"{art-capture(contents(),only:true);replay();return}
  if mode=="supplement"{heading[Supplementary data];s("supplement");s("supplementary");return}
  if mode=="cover"{heading[Cover letter];title();identity();s(safe("cover-letter"));return}
  heading[(1) Overview];heading(level:2)[Title];title();identity()
  if mode=="title"{abstract();return}
  if mode=="complete"{contents()}else{art-capture(contents())}
  statements();sec("Additional data references","data-references",level:1);sec("Additional illustration captions","figure-legends",level:1);sec("Additional table notes","table-legends",level:1)
  print-notes();refs()
  sec("Alt text for figures","alt-text",level:1);sec("Alt text for tables","alt-text-tables",level:1)
  sec("Supplementary note","supplementary-note",level:1)
  if mode=="complete"{if present("supplement") or present("supplementary"){heading[Supplementary data];s("supplement");s("supplementary")};if present(safe("cover-letter")){pagebreak(weak:true);heading[Cover letter];s(safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary"){block([Supplementary data are supplied separately.])};if present(safe("cover-letter")){block([Cover letter is supplied separately.])}}
}
