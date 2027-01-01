#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if mode=="main" and g("line_numbers",d:true)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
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
  let title-block()=block(width:100%,sticky:true,align(center,text(weight:"bold",meta.title)))
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      block(author-details(a))
      if a==corr{block([Corresponding author])}
    }
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let declaration-key(k)=if named and available(k){k}else{k+"-blind"}
  let title-fields()={
    title-block();identity()
    if named{
      for (label,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Conflict of interest","conflicts"),("Data availability","data-availability")){sect(label,if k in ("author-contributions","conflicts","data-availability"){declaration-key(k)}else{k})}
    }
  }
  let abstract-part()={
    heading(numbering:none)[Abstract];s("abstract")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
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
        if mode=="main"{block([Place table about here.])}
      }else{x}
    }
  }
  let notes-counter=counter("ctrj-endnote")
  show footnote.entry:e=>context{if not query(<ctrj-note>).any(m=>m.value.loc==e.note.location()){e}}
  let body-notes(content)={
    show footnote:f=>context{
      notes-counter.step()
      context{let n=notes-counter.get().first();[#metadata((loc:f.location(),n:n,body:f.body))<ctrj-note>#link(label("ctrj-note-"+str(n)),super(str(n)))]}
    }
    content
  }
  let notes()=context{
    let entries=query(<ctrj-note>).map(m=>m.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true);heading(numbering:none)[Footnotes]
      for e in entries{block([#metadata(none)#label("ctrj-note-"+str(e.n))#super(str(e.n)) #e.body])}
      s("notes")
    }
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let extra()={for (label,k) in (("Ethics","ethics"),("Consent","consent"),("AI use declaration","ai-declaration")){sect(label,declaration-key(k))}}
    let contents={for (i,x) in items.enumerate(){if i==stop{extra()};bare-content(x)};if stop==none{extra()}}
    oni-run-in-headings(contents,levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))
  }
  let appendix()=if available("appendix"){{
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    set figure(numbering:"A1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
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
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<bspi-art>])
        if not source-only{block(width:100%,[Place #f.supplement #if n!=none{n} about here.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);if not source-only{block([Place table about here.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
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
    title-block();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");s("supplementary-caption")
  }
  if mode=="title"{title-fields();return}
  if mode=="abstract"{abstract-part();return}
  if mode=="biography"{if named{title-block();sect("Author biography","author-biography")};return}
  if mode=="cover"{title-block();if named{identity();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")};return}
  if mode=="supplement"{supplement();refs();return}
  if mode=="appendix"{appendix();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});sect(if mode=="figures"{"Figure captions"}else{"Table captions"},if mode=="figures"{"figure-legends"}else{"table-legends"});return}
  if mode=="complete"{title-fields();pagebreak(weak:true);abstract-part();pagebreak(weak:true)}
  else{title-block();identity();if named and ("acknowledgements","funding","author-contributions","conflicts","data-availability","author-contributions-blind","conflicts-blind","data-availability-blind").any(available){block([Author declarations and acknowledgments accompany the title information.])};if available("abstract") or meta.keywords_list.len()>0{block([The abstract and keywords are supplied separately.])}}
  capture(body-notes(source()))
  if not named{sect("Author contributions","author-contributions-blind");sect("Conflict of interest","conflicts-blind");sect("Data availability","data-availability-blind")}
  refs();notes()
  if mode=="complete"{
    context{let rec=query(<bspi-art>).map(m=>m.value)
      if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
      if rec.any(r=>r.kind==image){pagebreak(weak:true);art(image)}
    }
    sect("Figure captions","figure-legends");sect("Table captions","table-legends")
    appendix()
    if named{sect("Author biography","author-biography");sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}
    if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
  }else{
    if available("appendix"){block([Appendices are supplied separately.])}
    if available("supplement") or available("supplementary-caption"){block([Supplementary material is supplied separately.])}
    if available("figure-legends") or available("table-legends"){block([Captions accompany the separate figure and table files.])}
    if named and available("author-biography"){block([Author biographies are supplied separately.])}
    if named and (available("cover-letter") or available("response-to-reviewers")){block([The cover letter and reviewer response are supplied separately.])}
  }
}
