#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"clinical")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"normal")
  set footnote(numbering:"1")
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
  show footnote.entry:e=>context{if not query(<bjao-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bjao-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        counter(footnote).update(n=>n - 1)
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bjao-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<bjao-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
    }
  }
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let title()=block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))
  let title-page()={
    title()
    for (label,k) in (("Short title","short_title"),("Abstract word count","abstract_word_count"),("Main text word count","word_count"),("Tables","table_count"),("Figures","figure_count"),("References","reference_count")){if has(g(k)){block([#strong(label): #g(k)])}}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    sect("Trial registration",key("trial-registration"));sect("Previous preliminary publication",key("preliminary-publication"))
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(",")+(if a==corr{"*"}else{""})
        [#a.name#if mark!=""{super(mark)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]
      }).join([, ],last:[ and ]))}
      for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{
        let ds=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if ds.len()>0{block([#if a==corr{[Corresponding author: ]}#a.name: #ds.join("; ")])}
      }
      sect("Contact details","contact-details");sect("Author note","author-note");sect("Group authorship","group-authorship");if available("group-members"){block([The full collaborator list appears in the Appendix.])}
    }
  }
  let abs-fields=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
  let structured=typ in ("clinical","laboratory","translational","protocol","qi","pilot","guideline","survey")
  let noabs=typ in ("case","book","correspondence","communication")
  let abs()={
    if available("abstract") or abs-fields.any(available){
      if noabs and mode!="complete" and mode!="abstract"{block([This article type does not require an abstract; supplied abstract is retained in the complete copy.])}
      else{
        heading(numbering:none,if structured{[Abstract]}else{[Summary]})
        s("abstract")
        if structured and abs-fields.any(available){
          block([*Background:* #s("abstract-background") #s("abstract-objective")])
          block([*Methods:* #s("abstract-methods")]);block([*Results:* #s("abstract-results")]);block([*Conclusions:* #s("abstract-conclusions")])
        }else{for k in abs-fields{s(k)}}
        if typ=="systematic"{sect("PROSPERO registration",key("prospero-registration"))}
      }
    }else if typ=="systematic"{sect("PROSPERO registration",key("prospero-registration"))}
  }
  let interests()={
    if available(key("conflicts")){sect("Declaration of interests",key("conflicts"))}
    else{
      heading(numbering:none)[Declaration of interests]
      if g("no_conflict",d:false){if meta.authors.len()==1{[The author declares that they have no conflicts of interest.]}else{[The authors declare that they have no conflict of interest.]}}
    }
  }
  let cover()=if named{
    title();sect("Cover letter","cover-letter");sect("Related publications","cover-related-work")
    if typ=="case"{sect("Patient permission for publication","patient-consent")}
    sect("Supplementary files","supplement-list")
  }
  let back-matter()={
    if available(key("author-contributions")){pagebreak(weak:true);sect("Authors' contributions",key("author-contributions"))}
    if named and available("acknowledgements"){pagebreak(weak:true);sect("Acknowledgements","acknowledgements")}
    pagebreak(weak:true);interests()
    if available(key("ai-declaration")){pagebreak(weak:true);sect("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",key("ai-declaration"))}
    if available(key("funding")){pagebreak(weak:true);sect("Funding",key("funding"))}
    if available(key("data-availability")){sect("Data availability",key("data-availability"))}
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
      sect("Trial registration",key("trial-registration"))
      if typ=="systematic"{sect("PROSPERO registration",key("prospero-registration"));sect("Protocol access",key("protocol-access"))}
    }
    {
      set heading(numbering:none)
      for (i,node) in items.enumerate(){
        if stop!=none and i==stop{ethics()}
        if node.func()==heading and node.at("depth",default:1)==1 and i>0{pagebreak(weak:true)}
        node
      }
      if stop==none{ethics()}
    }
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<bjao-art>])
        if not source-only{
          if f.kind==image and mode=="main"{block(width:100%,[#f.supplement #if n!=none{n} is supplied as a separate figure file.])}
          else{block(width:100%,[#f.supplement #if n!=none{n} is placed after the references.])}
        }
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bjao-art>]);if not source-only{block([Table is placed after the text.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<bjao-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[List of figure captions]
      for r in rec{
        if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}
        let cap=if r.title==none{""}else{number-text(r.title)}
        if has(r.alt) and r.alt!=cap{block([*Alt text:* #r.alt])}
      }
      s("figure-legends")
    }
  }
  let art(kind)=context{
    for (i,r) in query(<bjao-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none and (kind==table or mode=="figures"){r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  if mode=="abstract"{title();abs();return}
  if mode=="declaration"{title();interests();return}
  if mode=="supplement"{title();supplement();return}
  if mode=="figures"{
    {show footnote.entry:none;capture({art-source();appendix()},source-only:true)}
    art(image);return
  }
  title-page();pagebreak(weak:true);abs();pagebreak(weak:true)
  capture(source());sect("Notes","notes");back-matter()
  if available("appendix"){pagebreak(weak:true);capture(appendix())}
  if named and available("group-members"){sect("Appendix: Collaborators","group-members")}
  if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
  context{
    let rec=query(<bjao-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
  }
  sect("Additional table notes","table-legends");captions()
  if mode=="complete"{context{if query(<bjao-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image)}}}
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Online supplementary file S1: Additional material supplied separately.])};sect("Supplementary file list","supplement-list")
  }
  if named and ("cover-letter","cover-related-work","patient-consent").any(available){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter accompanies the submission separately.])}
  }
}
