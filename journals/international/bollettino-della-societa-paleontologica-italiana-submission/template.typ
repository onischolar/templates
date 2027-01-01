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
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document")
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:27.6pt,below:27.6pt,align(center,upper(h.body)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>[#smallcaps(h.body) – ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<bspi-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bspi-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bspi-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<bspi-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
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
  let title-block()={block(width:100%,sticky:true,meta.title);block([Abbreviated title: #g("short_title")])}
  let front()={
    title-block()
    if named{
      let corr=authors.find(a=>a.at("corresponding",default:false));if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      block(authors.map(a=>[#a.name#if a==corr{super("*")}]).join(", "))
      for a in authors{
        let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name",default:"")){v.name}else{v.at("name_en",default:"")}).filter(has).dedup()
        block([#a.name: #units.join(", ") #a.at("address",default:"") #a.at("email",default:"")])
      }
      if corr!=none{block([*Corresponding author:* #corr.name])}
    }
    if meta.keywords_list.len()>0{block([Key words: #meta.keywords_list.join(", ")])}
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
  }
  let declarations()=if named{sect("Acknowledgements","acknowledgements")}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","complete","figures","tables"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>])
        
      }else{x}
    }
  }
  let source()={
    oni-run-in-headings(bare-content(s("body")),levels:(3,4,5));bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{set heading(numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,sticky:true,[Appendix #counter(heading).display(h.numbering). #h.body]);bare-content(s("appendix"))}}
    if available("plates"){{counter(figure.where(kind:image)).update(0);show figure.where(kind:image):set figure(supplement:[Pl.]);bare-content(s("plates"))}}
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={
    for k in ("body","figures","tables","appendix"){only-art(s(k))}
    if available("plates"){{counter(figure.where(kind:image)).update(0);show figure.where(kind:image):set figure(supplement:[Pl.]);only-art(s("plates"))}}
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bspi-art>])
        if not source-only{block([#f.supplement #if n!=none{n} is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("bspi-independent-note").update(0)
    {
      show footnote:f=>{
        counter("bspi-independent-note").step()
        context{let mark=numbering("a",counter("bspi-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<bspi-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<bspi-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let captions()=context{
    let rec=query(<bspi-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table and r.title!=none) or available("table-legends"){heading(numbering:none)[Table captions];for r in rec.filter(r=>r.kind==table){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}};s("table-legends")}
    if rec.any(r=>r.kind==image and r.title!=none) or available("figure-legends"){heading(numbering:none)[Figure and plate captions];for r in rec.filter(r=>r.kind==image){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}};s("figure-legends")}
  }
  let art(kind)=context{
    for (i,r) in query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();heading(numbering:none)[Supplementary online material]
    set figure(numbering:n=>"S"+str(n));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("supplement");s("supplementary-caption")
  }
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});return}
  front();capture(source());declarations();refs();captions()
  if mode=="complete"{pagebreak(weak:true);art(table);pagebreak(weak:true);art(image)}
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Supplementary online material is supplied separately.])}
  }
}
