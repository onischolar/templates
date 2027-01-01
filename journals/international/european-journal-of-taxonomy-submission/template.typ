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
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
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
          let mark=("†","‡","§","|","¶","#").at(calc.rem(n - 1,6)) * (calc.floor((n - 1)/6)+1)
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
    let display=g("author_display_names").split("\n")
    let rors=g("institution_rors").split("\n")
    let lsids=g("author_lsids").split("\n")
    let af(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let units=authors.map(af).flatten().dedup()
    if authors.len()>0{
      block(authors.enumerate().map(((i,a))=>{
        let raw=a.name.split(" ")
        let shown=display.at(i,default:"")
        [#if has(shown){shown}else{raw.slice(0,calc.max(0,raw.len()-1)).join(" ")+" "+upper(raw.last())}#super(str(i+1))]
      }).join(", ",last:" & "))
    }
    for (i,u) in units.enumerate(){
      let marks=authors.enumerate().filter(((j,a))=>u in af(a)).map(((j,a))=>str(j+1)).join(",")
      let r=rors.at(i,default:"")
      block([#super(marks) #u #if has(r){r}])
    }
    for (i,a) in authors.enumerate(){
      let email=a.at("email",default:"")
      if has(email){block([#super(str(i+1)+if a==corr{"*"}else{""}) #email])}
      if has(a.at("orcid",default:"")){block([#super(str(i+1)) ORCID: #a.orcid])}
      let l=lsids.at(i,default:"")
      if has(l){block([#super(str(i+1)) LSID: #l])}
    }
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let front()={
    title-block();identity()
    if has(g("running_title")){block([Running title: #g("running_title")])}
    if named{
      heading(numbering:none)[Submission disclaimer]
      if g("submission_confirmed",d:false){[The present paper has not been submitted to another journal, nor will it be submitted within six months after initial submission to EJT. All co-authors are aware of the present submission.];parbreak()}
    }
    if mode=="title"{return}
    pagebreak(weak:true)
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    pagebreak(weak:true)
    if g("monograph_toc",d:false) and g("article_type",d:"research")=="monograph"{outline(title:[Contents]);pagebreak(weak:true)}
  }
  let declaration-key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    for (label,k) in (("Funding","funding"),("Data availability","data-availability"),("Author contribution","author-contributions"),("Competing interests","conflicts"),("Ethics","ethics")){
      if k in ("funding","data-availability","author-contributions") or available(declaration-key(k)){heading(numbering:none,label);s(declaration-key(k));parbreak()}
    }
    if named{sect("Acknowledgements","acknowledgements")}
  }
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
        
      }else{x}
    }
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if available(declaration-key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(declaration-key("ai-declaration"));parbreak()}
    let extra()={sect("Institutional abbreviations","institutional-abbreviations");sect("Specimen and sequence accessions","specimen-accessions");ai()}
    let di=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Discussion],[DISCUSSION]))
    for (i,x) in items.enumerate(){
      if stop!=none and stop==i{extra()}
      if di!=none and di==i{sect("Taxonomic treatments","taxon-descriptions")}
      bare-content(x)
    }
    if stop==none{extra()}
    if di==none{sect("Taxonomic treatments","taxon-descriptions")}
    bare-content(s("figures"));bare-content(s("tables"))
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
  let art-source()={for k in ("body","figures","tables","taxon-descriptions","appendix"){only-art(s(k))}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bspi-art>])
        if not source-only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="text"{[is supplied separately; caption follows references.]}else{[follows references.] }])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);if not source-only{block(if mode=="text"{[Table is supplied separately.]}else{[Table follows references.]})}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<bspi-art>).map(m=>m.value)
    if rec.any(r=>r.kind==image and r.title!=none) or available("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];for r in rec.filter(r=>r.kind==image){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}}}
    if rec.any(r=>r.kind==table and r.title!=none) or available("table-legends"){pagebreak(weak:true);heading(numbering:none)[Table captions];for r in rec.filter(r=>r.kind==table){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}}}
  }
  let art(kind)=context{
    for (i,r) in query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none{r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();block([European Journal of Taxonomy]);if named and corr!=none{block([#corr.name: #author-details(corr)])};heading(numbering:none)[Supplementary online material]
    set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");s("supplementary-caption")
  }
  if mode=="title"{front();return}
  if mode=="cover"{title-block();if named{if corr!=none{block([#corr.name: #author-details(corr)])};sect("Cover letter","cover-letter");heading(numbering:none)[Suggested reviewers];s("suggested-reviewers");sect("Opposed reviewers","opposed-reviewers");sect("Response to reviewers","response-to-reviewers")};return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});return}
  front();capture(source());sect("Additional notes","notes");declarations();refs()
  if mode=="text"{captions()}else{
    context{
      let rec=query(<bspi-art>).map(m=>m.value)
      if rec.any(r=>r.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];art(image)}
      if rec.any(r=>r.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];art(table)}
    }
  }
  sect("Figure legends","figure-legends");sect("Table legends","table-legends");sect("Index","index")
  if ("supplement","supplementary-caption").any(available){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{sect("Supplementary file descriptions","supplementary-caption");block([Supplementary files accompany the manuscript separately.])}
  }
  if named and ("cover-letter","suggested-reviewers","opposed-reviewers","response-to-reviewers").any(available){if mode=="complete"{sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Opposed reviewers","opposed-reviewers");sect("Response to reviewers","response-to-reviewers")}else{block([Cover letter and reviewer details accompany the manuscript separately.])}}
}
