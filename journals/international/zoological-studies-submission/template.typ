#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8.7pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+right,header:align(left,text(size:12pt,weight:"bold",[Zoological Studies])))
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,upper(h.body)))
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<bspi-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bspi-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bspi-table-note>#super(mark)]

        }
      }
      body
    }
    context{
      let entries=query(<bspi-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}

    }
  }

  let artwork(p)=if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    (units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")
  }
  let title-block()=block(width:100%,sticky:true,strong(meta.title))
  let identity()=if named{
    let af(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let units=authors.map(af).flatten().dedup()
    if authors.len()>0{block(authors.map(a=>[#a.name#if units.len()>1{super(af(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if a==corr or a.at("corresponding",default:false){super("*")}]).join(", ",last:", and "))}
    for (i,u) in units.enumerate(){
      block(emph([#if units.len()>1{super(str(i+1))} #u]))
      for a in authors.filter(a=>u in af(a)){if has(a.at("email",default:"")){block(emph([#if a==corr or a.at("corresponding",default:false){[\*Correspondence: ]}E-mail: #a.email (#a.name)]))}}
    }
    for a in authors{if has(a.at("orcid",default:"")){block(emph([#a.name: ORCID #a.orcid]))}}
    if available("equal-contribution"){block([#super("§") #s("equal-contribution")])}
    if has(g("submission_date")){block(emph([(submitted #g("submission_date"))]))}
    if has(g("publication_lsid")){block(g("publication_lsid"))}
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let front()={
    title-block();identity()
    if mode=="title"{return}
    if available("abstract"){s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
    if named and corr!=none{block([*Correspondence:* #corr.name, #author-details(corr)])}
  }
  let declaration-key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    for (label,k,confirmed) in (("Authors’ contributions","author-contributions",false),("Competing interests","conflicts",false),("Availability of data and materials","data-availability",false),("Consent for publication","consent-publication",g("no_personal_data",d:false)),("Ethics approval consent to participate","ethics",g("no_human_lab_animal",d:false))){
      block([#strong(label): #if available(declaration-key(k)){s(declaration-key(k))}else if confirmed{[Not applicable.]}])
    }
  }
  let cover()={
    set par(leading:1.8pt,spacing:5pt)
    if named{
      if has(g("submission_date")){block(g("submission_date"))}
      block([Dear Editor-in-Chief,]);title-block()
      sect("1. Suitability of manuscript","cover-letter")
      heading(numbering:none)[2. Exclusive submission]
      if g("sole_submission_confirmed",d:false){[I confirm this manuscript is not under consideration elsewhere.];parbreak()}
      heading(numbering:none)[3. Three suggested Associate Editors];s("associate-editors")
      heading(numbering:none)[4. Suggested reviewers (at least four)];s("suggested-reviewers")
      heading(numbering:none)[5. Compliance with ethics];declarations()
      if corr!=none{block([Sincerely,]);block([#corr.name, #author-details(corr)])}
      sect("Opposed reviewers","opposed-reviewers");sect("Response to reviewers","response-to-reviewers")
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if input==none{return}
    if mode not in ("main","complete","figures","tables"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>])
        
      }else{x}
    }
  }
  let source()={
    bare-content(s("body"));bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{
      set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
      show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #counter(heading).display(it.numbering). #it.body])
      bare-content(s("appendix"))
    }}
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={for k in ("body","figures","tables","appendix"){only-art(s(k))}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bspi-art>])
        if not source-only{block(width:100%,[#f.supplement #if n!=none{n} follows references.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);if not source-only{block([Table follows references.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];set par(leading:15.6pt,spacing:15.6pt);for r in rec{if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}};s("figure-legends")}
  }
  let art(kind)=context{
    for (i,r) in query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if (kind==table or mode=="figures") and r.title!=none{r.title}])}
      if r.kind==table{set par(leading:1.8pt,spacing:1.8pt);table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();block([Zoological Studies]);if named and corr!=none{block([#corr.name: #author-details(corr)])};heading(numbering:none)[Supplementary online material]
    set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");s("supplementary-caption")
  }
  if mode=="title"{front();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});return}
  front();capture(source());sect("Additional notes","notes");sect("List of abbreviations","abbreviations")
  if named{sect("Acknowledgments","acknowledgements")}
  sect("AI use declaration",declaration-key("ai-declaration"));sect("Source note",declaration-key("source-note"))
  declarations();refs();captions()
  context{let rec=query(<bspi-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
    if rec.any(r=>r.kind==image){pagebreak(weak:true);art(image)}
  }
  sect("Table legends","table-legends");sect("Index","index")
  if ("supplement","supplementary-caption").any(available){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{sect("Supplementary file descriptions","supplementary-caption");block([Supplementary files accompany the manuscript separately.])}
  }
  if named and ("cover-letter","associate-editors","suggested-reviewers","opposed-reviewers","response-to-reviewers").any(available){if mode=="complete"{pagebreak(weak:true);cover()}else{block([Cover letter and reviewer details accompany the manuscript separately.])}}
}
