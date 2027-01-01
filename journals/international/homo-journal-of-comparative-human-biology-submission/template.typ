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
  set par(leading:1.8pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode!="figures"{"1"}else{none},numbering-scope:"document")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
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
  show footnote.entry:e=>context{if not query(<homo-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("homo-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<homo-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<homo-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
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
  let front()={
    block(width:100%,sticky:true,strong(meta.title))
    if named{
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has)).flatten().dedup()
      let corr=authors.find(a=>a.at("corresponding",default:false));if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      block(authors.map(a=>{let own=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has);[#a.name#super(own.map(u=>str(units.position(x=>x==u)+1)).join(","))]}).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      if corr!=none{block([*Corresponding author:* #corr.name #g("correspondence_address") #corr.at("email",default:"")])}
    }
    context {let all=query(<homo-art>).map(x=>x.value);block([Number of figures: #all.filter(x=>x.kind==image).len()]);block([Number of tables: #all.filter(x=>x.kind==table).len()])}
    if available("abstract"){heading(numbering:none)[Summary];s("abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    pagebreak(weak:true)
  }
  let declarations()=if named{sect("Acknowledgements","acknowledgements")}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:0pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","complete","figures"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<homo-art>])
        
      }else{x}
    }
  }
  let source()={
    bare-content(s("body"));bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{set heading(numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));bare-content(s("appendix"))}}
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<homo-art>])
        if not source-only and f.kind==image{block([Figure #if n!=none{n} is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<homo-art>]);}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("homo-independent-note").update(0)
    {
      show footnote:f=>{
        counter("homo-independent-note").step()
        context{let mark=numbering("a",counter("homo-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<homo-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<homo-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let captions()=context{
    let rec=query(<homo-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.any(r=>r.title!=none) or available("figure-legends"){
      heading(numbering:none)[Figure captions]
      for r in rec{if r.title!=none{block([Figure #if r.n!=none{r.n}. #r.title])}}
      s("figure-legends")
    }
  }
  let endtables()=context{
    for r in query(<homo-art>).map(m=>m.value).filter(r=>r.kind==table){
      pagebreak(weak:true)
      if r.title!=none or r.n!=none{block(width:100%,sticky:true,[#strong[Table #if r.n!=none{r.n}.] #if r.title!=none{r.title}])}
      table-body(r.body)
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    s("table-legends")
  }
  let figures()=context{
    for (i,r) in query(<homo-art>).map(m=>m.value).filter(r=>r.kind==image).enumerate(){
      if i>0{pagebreak(weak:true)}
      r.body
      if r.title!=none{block([Figure #if r.n!=none{r.n}. #r.title])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  if mode=="figures"{show footnote.entry:none;capture(source(),source-only:true);figures();return}
  front();capture(source());declarations();refs();captions();endtables()
  if mode=="complete"{pagebreak(weak:true);figures()}
}
