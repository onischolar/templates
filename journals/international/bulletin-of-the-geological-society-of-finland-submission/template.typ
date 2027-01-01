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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document")
  set heading(numbering:(..ns)=>if ns.pos().len()<=3{numbering("1.1.",..ns.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering).]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<bgsf-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bgsf-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bgsf-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<bgsf-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if mode!="artwork" and entries.len()>0{counter(footnote).update(n=>n - entries.len())}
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
  let title-block()=if has(meta.title){block(width:100%,below:13.8pt,sticky:true,strong(meta.title))}
  let identity()=if named{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has)).flatten().dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    let names=authors.map(a=>{
      let own=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has)
      [#a.name#super(own.map(u=>str(units.position(x=>x==u)+1)).join(",")+if a==corr{"*"}else{""})]
    })
    block(names.join([, ]));for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
  }
  let correspondence()=if named{
    let corr=authors.find(a=>a.at("corresponding",default:false));if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none and has(corr.at("email",default:"")){block([*Corresponding author* (e-mail: #corr.email).])}
  }
  let title-page()={title-block();identity()}
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    correspondence()
  }
  let declarations()={
    if named and (available("acknowledgements") or available("ai-declaration")){heading(numbering:none)[Acknowledgements];s("acknowledgements");if available("ai-declaration"){s("ai-declaration")}}
    else if not named and available("ai-declaration-blind"){sect("Acknowledgements","ai-declaration-blind")}
    heading(numbering:none)[Authorship contribution statement];s(if named{"author-contributions"}else{"author-contributions-blind"})
    sect("Supplementary data","data-availability")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","artwork"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bgsf-art>])
        if mode=="main"{block(width:100%,above:8.7pt,below:8.7pt,align(center,strong[Table is supplied in the separate tables file.]))}
      }else{x}
    }
  }
  let source()={
    oni-run-in-headings(bare-content(s("body")),levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))

  }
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
      if f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bgsf-art>])
        if not source-only{block(width:100%,above:8.7pt,below:8.7pt,[Table #if n!=none{n} is supplied in the separate tables file.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bgsf-art>]);if not source-only{pdf.artifact(block(width:100%,above:8.7pt,below:8.7pt,align(center,strong[Table is supplied in the separate tables file.])))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let separate-artwork()=context{
    for (i,r) in query(<bgsf-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}else if r.title!=none{block(r.title)}
      if r.kind==table{cap;v(5pt,weak:true);table-body(r.body)}
      else{r.body;v(5pt,weak:true);cap}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    sect("Figure legends","figure-legends");sect("Table legends","table-legends")
  }
  let supplement()={
    heading(numbering:none)[Electronic appendices]
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):h=>block(width:100%,sticky:true,[#strong[Electronic Appendix #counter(heading).display(h.numbering). #h.body]])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>"A"+str(n))
    s("appendix");s("supplement")
  }
  if mode=="cover"{title-page();if named{for a in authors{block([#a.name — #a.at("email",default:"")])};sect("Cover letter","cover-letter");sect("Potential reviewers","reviewer-suggestions")};return}
  if mode=="supplement"{show:oni-figures.with(layout:artwork);supplement();refs();return}
  if mode=="artwork"{
    capture(art-source(),source-only:true);separate-artwork();return
  }
  title-page();abstract()
  if mode=="complete"{{show:oni-figures.with(layout:artwork);source()}}else{capture(source())}
  declarations();refs()
  if available("appendix") or available("supplement"){
    if mode=="complete"{pagebreak(weak:true);{show:oni-figures.with(layout:artwork);supplement()}}
    else{block([Electronic appendices are supplied separately and deposited in a permanent DOI repository upon acceptance.])}
  }
  if mode=="complete" and named{sect("Cover letter","cover-letter");sect("Potential reviewers","reviewer-suggestions")}
}
