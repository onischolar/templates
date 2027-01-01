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
  let lead=15.6pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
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
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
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
  let title-block()=block(width:100%,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  let identity()=if named{
    set par(first-line-indent:0pt)
    let names=g("author_display_names").split("\n")
    let af(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let units=authors.map(af).flatten().dedup()
    if authors.len()>0{block(width:100%,align(center,text(size:14pt,authors.enumerate().map(((i,a))=>[#if has(names.at(i,default:"")){names.at(i)}else{a.name}#if units.len()>0{super(af(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if a==corr{super("*")}]).join(", ",last:if authors.len()==2{" and "}else{", "})) ))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors{if has(a.at("address",default:"")){block([#a.name: #a.address])};if has(a.at("orcid",default:"")){block([#a.name: ORCID #a.orcid])}}
    if available("equal-contribution"){block([#super("‡") #s("equal-contribution")])}
    if corr!=none{block([*Corresponding author.* #corr.name, #author-details(corr)])}
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let front()={
    title-block();identity()
    if mode=="title"{return}
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted().join(", ")])}
  }
  let declaration-key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if ("appendix","supplement","supplementary-caption").any(available){heading(numbering:none)[Supplementary Material];s("supplementary-caption");if mode=="main"{block(if available("appendix"){[Supplementary material, including the appendix, is supplied separately.]}else{[Supplementary material is supplied separately.]})}}
    for (label,k) in (("Data availability","data-availability"),("Author contributions","author-contributions"),("Conflict of interest","conflicts"),("Source note","source-note")){sect(label,declaration-key(k))}
    heading(numbering:none)[Funding]
    if named and available("funding"){s("funding")}else if g("no_funding",d:false){[None declared]}
    if named{sect("Acknowledgements","acknowledgements")}
  }
  let short=g("article_type",d:"research")=="note"
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if input==none{return}
    if mode not in ("main","complete","text","figures","tables"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>])
        if mode=="main"{block([Table is supplied separately.])}
      }else{x}
    }
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let extra()={for (label,k) in (("Animal ethics","ethics"),("Informed consent","consent"),("AI use declaration","ai-declaration")){sect(label,declaration-key(k))}}
    {
      show heading:h=>if short{[#h.body. ]}else{h}
      let body-content={for (i,x) in items.enumerate(){if i==stop{extra()};bare-content(x)};if stop==none{extra()}}
      if short{oni-run-in-headings(body-content,levels:(1,2,3,4,5))}else{body-content}
    }
    bare-content(s("figures"));bare-content(s("tables"))
  }
  let appendix()=if available("appendix"){{
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #counter(heading).display(it.numbering). #it.body])
    bare-content(s("appendix"))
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<bspi-art>])
        if not source-only{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);if not source-only{block([Table is supplied separately.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[List of figure captions]
      for r in rec{
        if r.title!=none{block([Figure #if r.n!=none{r.n}. #r.title])}
        let alt=r.at("alt",default:none);let cap=r.title
        let meaningful=has(alt) and alt!=cap and alt!=(if cap==none{""}else{cap.at("text",default:"")})
        block([Alt text: #if meaningful{alt}else{[Add a meaningful alternative description before submission.]}])
      }
      s("figure-legends")
    }
  }
  let art(kind)=context{
    for (i,r) in query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if (kind==table or mode=="figures") and r.title!=none{r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();block([Journal of Crustacean Biology]);if named and corr!=none{block([#corr.name: #author-details(corr)])};heading(numbering:none)[Supplementary online material]
    set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");appendix();if mode!="complete"{s("supplementary-caption")}
  }
  if mode=="title"{front();return}
  if mode=="cover"{title-block();if named{if corr!=none{block([#corr.name: #author-details(corr)])};sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Opposed reviewers","opposed-reviewers");sect("Response to reviewers","response-to-reviewers");sect("Animal ethics","ethics");sect("Informed consent","consent");sect("AI use declaration","ai-declaration")};return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});if mode=="tables"{sect("Table captions","table-legends")};return}
  front();capture(source());sect("Additional notes","notes");declarations();refs();captions()
  if mode=="complete"{context{let rec=query(<bspi-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
    if rec.any(r=>r.kind==image){pagebreak(weak:true);art(image)}
  }}
  if mode=="complete"{sect("Table captions","table-legends");sect("Index","index")}else{
    if available("table-legends"){block([Table captions accompany the separately submitted tables.])}
    sect("Index","index")
  }
  if ("appendix","supplement","supplementary-caption").any(available) and mode=="complete"{pagebreak(weak:true);supplement()}
  if named and ("cover-letter","suggested-reviewers","opposed-reviewers","response-to-reviewers").any(available){if mode=="complete"{sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Opposed reviewers","opposed-reviewers");sect("Response to reviewers","response-to-reviewers")}else{block([Cover letter and reviewer details accompany the manuscript separately.])}}
}
