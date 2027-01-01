#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"review")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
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
  show footnote.entry:e=>context{if not query(<anncom-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("anncom-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        counter(footnote).update(n=>n - 1)
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<anncom-table-note>#super(mark)]

        }
      }
      body
    }
    context{
      let entries=query(<anncom-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}

    }
  }


  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,sticky:true,align(center,strong(meta.title)))
  let author-details(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    (units+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")
  }
  let required(t,k,flag)={
    heading(numbering:none,t)
    if available(k){s(k)}else if g(flag,d:false){[None declared.]}
    parbreak()
  }
  let method-labels=([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods])
  let body-items=if available("body"){s("body").at("children",default:(s("body"),))}else{()}
  let method-index=body-items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in method-labels)
  let title-page()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{
      for a in authors{
        block(width:100%,align(center,strong(a.name)))
        block(width:100%,align(center,author-details(a)))
        if a==corr{block(width:100%,align(center,[Corresponding author]))}
      }
      sect("Contact details","contact-details")
      sect("Author note","author-note")
      sect("Equal contributions","equal-contributions")
      required("Funding","funding","no_funding")
      required("Conflicts of interest","conflicts","no_conflict")
      if available("acknowledgements") or (method-index==none and available("ai-declaration")){
        heading(numbering:none)[Acknowledgments];s("acknowledgements")
        if method-index==none and available("ai-declaration"){parbreak();s("ai-declaration")};parbreak()
      }
      for (t,k) in (("Data availability","data-availability"),("Ethical approval","ethics"),("Consent","consent"),("Clinical trial registration","trial-registration"),("Permissions","permissions"),("Author contributions","author-contributions"),("Biographical statements","biography")){sect(t,k)}
    }
  }
  let abstract-part()={
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    sect("Translated abstract","abstract-translated")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    sect("Lay summary","lay-summary")
  }
  let cover()=if named{
    title()
    block([Article type: #if typ=="review"{[Review Article]}else if typ=="theory"{[Theoretical Article]}else if typ=="essay"{[Critical Essay]}else if typ=="letter"{[Letter to the Editor]}else if typ=="book"{[Book Review]}else{[Invited Article]}])
    sect("Cover letter","cover-letter")
    sect("Related submissions and differences","related-submissions")
    sect("Potential peer reviewers","recommended-reviewers")
    sect("Non-preferred reviewers","opposed-reviewers")
    sect("AI disclosure","ai-declaration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declaration-key(k)=if named and available(k){k}else{k+"-blind"}
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let extra()=sect("AI use declaration",declaration-key("ai-declaration"))
    if stop==none{
      oni-run-in-headings(body,levels:(4,5))
      if mi!=none{extra()}else if not named{sect("Acknowledgments","ai-declaration-blind")}
    }
    else{oni-run-in-headings(items.slice(0,stop).join(),levels:(4,5));extra();oni-run-in-headings(items.slice(stop).join(),levels:(4,5))}
    s("figures");s("tables")
  }
  let appendix()=if available("appendix"){{
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #counter(heading).display(it.numbering). #it.body])
    s("appendix")
  }}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<anncom-art>])
        if not source-only{
          if f.kind==image and mode=="main"{block(width:100%,[#f.supplement #if n!=none{n} is supplied as a separate figure file.])}
          else{block(width:100%,[#f.supplement #if n!=none{n} is placed after the references.])}
        }
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<anncom-art>]);if not source-only{block([Table is placed after the text.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<anncom-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[List of figure captions]
      for r in rec{
        if r.title!=none{block([Figure #if r.n!=none{r.n}. #r.title])}
        let cap=if r.title==none{""}else{number-text(r.title)}
        block([*Alt text:* #if has(r.alt) and r.alt!=cap{r.alt}else{[Please supply an informative description for this figure.]}])
      }
      s("figure-legends")
    }
  }
  let art(kind)=context{
    for (i,r) in query(<anncom-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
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
    set figure(numbering:"S1");show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");s("supplementary-caption")
  }

  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{title();block([Annals of the International Communication Association]);supplement();return}
  if mode=="figures"{
    {show footnote.entry:none;capture({art-source();only-art(s("appendix"))},source-only:true)}
    art(image);return
  }
  if named{title-page();pagebreak(weak:true)}
  title();abstract-part()
  capture(source())
  if not named{
    for (t,k) in (("Data availability","data-availability-blind"),("Ethical approval","ethics-blind"),("Conflicts of interest","conflicts-blind"),("Author contributions","author-contributions-blind")){sect(t,k)}
  }
  sect("Additional notes","notes");refs()
  capture(appendix())
  captions()
  context{
    let rec=query(<anncom-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
    if mode=="complete" and rec.any(r=>r.kind==image){pagebreak(weak:true);art(image)}
  }
  sect("Additional table notes","table-legends")
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is supplied separately.])}
  }
  if named and ("cover-letter","related-submissions","recommended-reviewers","opposed-reviewers").any(available){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter and proposed reviewers accompany the submission separately.])}
  }
}
