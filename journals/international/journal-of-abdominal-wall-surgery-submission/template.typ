#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"research")
  let named=not meta.is_blind and mode!="supplement"
  let authors=if named{meta.authors}else{()}
  set document(title:if mode=="supplement"{"Supplementary material"}else{meta.title},author:authors.map(a=>a.name))
  let lead=1.8pt
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{corr=(c,)}}
  let moved=authors.filter(a=>has(a.at("present_address",default:"")))
  let address-mark(a)=numbering("*",moved.position(x=>x==a)+2)
  set page(paper:"a4",margin:1in,numbering:if mode=="supplement"{none}else{"1"},number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if mode=="supplement" or not g("line_numbers",d:true){none}else{"1"})
  show par.line:set text(size:9pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):upper
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"normal")
  set footnote(numbering:"1")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<jaws-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jaws-inline-note>).any(m=>m.value==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jaws-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        counter(footnote).update(n=>n - 1)
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jaws-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<jaws-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
    }
  }
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let title-prefix=if typ=="case" and not lower(meta.title).starts-with("case report:"){"Case Report: "}else if typ=="commentary" and not lower(meta.title).starts-with("commentary:"){"Commentary: "}else{""}
  let title()=block(width:100%,sticky:true,text(size:16pt,weight:"bold",title-prefix+meta.title))
  let title-page()={
    title()
    for (label,k) in (("Running title","short_title"),("Word count","word_count"),("Tables","table_count"),("Figures","figure_count")){if has(g(k)){block([#strong(label): #g(k)])}}
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")+(if a in corr{"*"}else{""})
        [#a.name#if mark!=""{super(mark)}#if has(a.at("present_address",default:"")){super(address-mark(a))}#if has(a.at("note",default:"")){footnote(a.note)}]
      }).join([, ],last:[ and ]))}
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      if corr.len()>0{block([*Correspondence:*]);for a in corr{block([#a.name #a.at("email",default:"")])}}
      for a in authors{
        let ds=("department","location","address","orcid").map(k=>a.at(k,default:"")).filter(has)
        if ds.len()>0{block([#a.name: #ds.join("; ")])}
      }
      for a in authors{if has(a.at("present_address",default:"")){block([#address-mark(a) #a.name: #a.present_address])}}
      sect("Contact details","contact-details");sect("Author note","author-note");sect("Group authorship","group-authorship")
    }
  }
  let noabs=typ in ("commentary","letter","editorial","opinion")
  let abs()={
    if available("abstract"){
      if noabs and mode!="complete"{block([This article type does not require an abstract; supplied abstract is retained in the complete copy.])}
      else{heading(numbering:none)[Abstract];s("abstract")}
    }
    sect("Trial registration",key("trial-registration"))
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let back-matter()={
    sect("Conflict of Interest Statement",key("conflicts"))
    if named{sect("Author Contributions","credit")}
    sect("Funding",key("funding"));sect("Data Availability Statement",key("data-availability"))
    if named{sect("Abbreviations","abbreviations");sect("Acknowledgments","acknowledgements");sect("Collaborators","group-members")}else{sect("Abbreviations","abbreviations")}
    sect("AI-assisted writing",key("ai-declaration"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ethics()={
      sect("Ethics approval",key("ethics"));sect("Consent",key("consent"))
      sect("Use of artificial intelligence in research",key("ai-research"))
    }
    let results=false
    for (i,node) in items.enumerate(){
      if stop!=none and i==stop{ethics()}
      if node.func()==heading and node.at("depth",default:1)==1{results=lower(number-text(node.body)) in ("results","results and discussion")}
      if results{show footnote:f=>context{counter(footnote).update(n=>n - 1);[ (#f.body)#metadata(f.location())<jaws-inline-note>]};node}else{node}
    }
    if stop==none{ethics()}
    if typ=="case" or available("case-perspective"){sect("Patient perspective","case-perspective")}
    if named and available("protocol-author-justification"){sect("Author contribution justification","protocol-author-justification")}
    s("figures");s("tables")
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:bits.len())
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>letter+"."+str(n));set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
        show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #letter. #it.body])
        if cuts.len()==0{heading(level:1,[Appendix])}
        bits.slice(start,end).join()
      }
    }
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={for k in ("body","figures","tables"){only-art(s(k))}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let original=if p==none{f.body}else{p.body};let alts=graphic-alt(original).filter(has);let alt=if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<jaws-art>])
        if not source-only{
          if f.kind==image and mode=="main"{block(width:100%,[#f.supplement #if n!=none{n} is supplied as a separate figure file.])}
          else{block(width:100%,[#f.supplement #if n!=none{n} is placed after the references.])}
        }
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jaws-art>]);if not source-only{block([Table is placed after the text.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<jaws-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){
      heading(numbering:none)[Figure captions]
      for r in rec{
        if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}
        let cap=if r.title==none{""}else{number-text(r.title)}
        if has(r.alt) and r.alt!=cap{block([*Alt text:* #r.alt])}
      }
      s("figure-legends")
    }
  }
  let art(kind)=context{
    for (i,r) in query(<jaws-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none and (kind==table or mode=="figures"){r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    set par.line(numbering:none)
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="contribution"{if named{sect("Contribution to the field","contribution-statement")};return}
  if mode=="supplement"{supplement();return}
  if mode=="figures"{
    {show footnote.entry:none;capture({art-source();appendix()},source-only:true)}
    art(image);return
  }
  title-page();abs();if available("commented-article"){sect("Article discussed","commented-article")}
  capture(source());sect("Notes","notes");back-matter()
  if available("appendix"){capture(appendix())}
  if available("bibliography") or available("bib_manual"){refs()}
  context{
    let rec=query(<jaws-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
  }
  sect("Additional table notes","table-legends");captions()
  if mode=="complete"{context{if query(<jaws-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image)}}}
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Online supplementary file S1: Additional material supplied separately.])}
  }
  if named and available("contribution-statement"){
    if mode=="complete"{pagebreak(weak:true);sect("Contribution to the field","contribution-statement")}else{block([Contribution to the field is submitted separately.])}
  }
}
