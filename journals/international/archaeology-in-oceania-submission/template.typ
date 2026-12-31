#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revision","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,justify:false)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set math.equation(numbering:"(1)")
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(left,strong(meta.title)))
  let identity()=if named{
    set par(leading:3.8pt,spacing:3.8pt)
    let moved=people.filter(a=>has(a.at("present_address",default:"")))
    for a in people{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#strong(a.name)#if moved.contains(a){super("*"*(moved.position(x=>x==a)+1))}#if units.len()>0{[, #units.join("; ")]}])
      let info=("department","address","location","email","phone","orcid","note").map(k=>a.at(k,default:"")).filter(has).dedup()
      if info.len()>0{block(info.join("; "))}
    }
    for (i,a) in moved.enumerate(){block([#super("*"*(i+1)) Present address (#a.name): #a.present_address])}
    let a=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if a==none{a=people.find(a=>has(a.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email])}
    sec("Contact details","contact-details");sec("Author note","author-note")
  }
  let abstract()={
    sec("Abstract","abstract")
    if present("abstract-fr"){heading[Résumé];{set text(lang:"fr");s("abstract-fr")};parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let notes=counter("arco-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:none
  let as-endnote(f)=context{
    notes.step()
    context{let n=notes.get().first();[#metadata((n:n,body:f.body))<arco-note>#link(label("arco-note-"+str(n)),super(str(n)))]}
  }
  show footnote:as-endnote
  let print-notes()=context{
    let rows=query(<arco-note>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading[Endnotes]
      for n in rows{block([#metadata(none)#label("arco-note-"+str(n.n))#super(str(n.n)) #n.body])}
      s("notes")
    }
  }
  let table-body(body)=context{
    let owner=here()
    let tc=counter("arco-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first()-1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#metadata((owner:owner,mark:mark,body:f.body))<arco-table-symbol-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<arco-table-symbol-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:3pt,[#super(e.mark) #e.body])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let artwork(content,only:false,tables:true,images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==table and tables) or (f.kind==image and images){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<arco-art>])
        if not only{block([#f.supplement #n#if f.kind==table and mode=="manuscript"{[ appears after the endnotes.]}else{[ supplied separately.]}])}
      }else if not only{f}
    }
    show image:i=>if images{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:i.at("alt",default:none)))<arco-art>])
      if not only{block([Uncaptioned illustration supplied separately.])}
    }else if not only{i}
    if tables or only{
      show table:t=>if tables{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<arco-art>#if not only{block(if mode=="manuscript"{[Uncaptioned table appears after the endnotes.]}else{[Uncaptioned table supplied separately.]})}])}
      if only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
        show footnote:none
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let replay(kind,captions:false,independent:false)=context{
    let rows=query(<arco-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if captions and rows.len()>0{heading[Figure captions]}
    for (i,r) in rows.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      let t=if kind==table{[Table]}else{[Figure]}
      if captions{if r.n!=none{block([#strong(t) #r.n. #r.title])}else{block([Uncaptioned illustration])}}
      else if kind==table{
        if r.n!=none{block(sticky:true,[#strong(t) #r.n. #r.title])}
        table-body(r.body)
      }else{
        if r.n==none{align(center,r.body)}else{
          set figure(numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"I.1",supplement:[Appendix])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Additional material]}
    c
  }}
  let core()={abstract();s("body");s("figures");s("tables")}
  let all()={core();appendix()}
  let declarations()={
    if named{sec("Acknowledgements","acknowledgements");sec("Funding","funding")}
    heading[Disclosure statement]
    if present(safe("conflicts")){s(safe("conflicts"))}else if g("no_conflicts",d:false){[The authors declare no conflicts of interest.]}
    heading[Data accessibility statement];s(safe("data-availability"))
    sec("Ethical considerations",safe("ethics"));sec("Informed consent",safe("consent"));sec("AI disclosure",safe("ai-use"));sec("Data references","data-references")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let cover()={
    heading[Cover letter]
    title();identity()
    if g("confirm_originality",d:false){block([The authors confirm that this submission has not been published or submitted elsewhere.])}
    if g("confirm_authors",d:false){block([All authors have contributed significantly and agree to the contents of the manuscript.])}
    sec("Author contributions",safe("author-contributions"));s(safe("cover-letter"))
  }
  if mode=="figures"{artwork(all(),only:true);replay(image,independent:true);return}
  if mode=="tables"{artwork(all(),only:true);replay(table,independent:true);return}
  if mode=="captions"{artwork(all(),only:true);replay(image,captions:true);s("figure-legends");return}
  if mode=="supplement"{heading[Supplementary data];s("supplement");s("supplementary");return}
  if mode=="cover"{cover();return}
  if mode=="title"{title();identity();if named{declarations();sec("Author contributions","author-contributions")};return}
  title();identity()
  if mode=="complete"{core();appendix()}else{artwork(core())}
  declarations();refs();print-notes()
  if mode=="manuscript"{replay(table);artwork(appendix(),tables:false)}
  else if mode=="revision"{artwork(appendix())}
  if mode!="complete"{replay(image,captions:true)}
  sec("Additional figure captions","figure-legends");sec("Additional table notes","table-legends")
  sec("Supplementary note","supplementary-note")
  if mode=="complete"{if present("supplement") or present("supplementary"){heading[Supplementary data];s("supplement");s("supplementary")};if present(safe("cover-letter")) or present(safe("author-contributions")){pagebreak(weak:true);cover()}}
  else{if present("supplement") or present("supplementary"){block([Supplementary data supplied separately.])};if present(safe("cover-letter")) or present(safe("author-contributions")){block([Cover letter supplied separately.])}}
}
