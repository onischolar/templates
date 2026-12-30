#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,text(weight:"bold",smallcaps(h.body)))
  show heading.where(level:2):h=>block(width:100%,text(weight:"regular",smallcaps(h.body)))
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):h=>text(weight:"regular",[#h.body. — ])
  show heading.where(level:5):h=>text(weight:"regular",[#h.body. — ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:5pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let sec(k,h)=if has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,{set par(first-line-indent:0pt);align(center,strong(meta.title))})}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a.at("corresponding",default:false){[ (Correspondence)]}])
    }
    if has(g("correspondence_address")) or has(s("correspondence")){block([*Correspondence:* #g("correspondence_address") #s("correspondence")])}
  }
  let bios()=if named{sec("author-details",[Biographical statements])}
  let ack()=if named and (has(s("acknowledgements")) or has(s("ai-disclosure"))){
    heading(numbering:none,outlined:false)[Acknowledgment note]
    s("acknowledgements");parbreak();s("ai-disclosure")
  }
  let abstract()={sec("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;p.body;p.note;p.footnotes}
    else{p.body;p.captions;p.note;p.footnotes}
  })
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        oni-run-in-headings(pieces.slice(start,stop).join(),levels:(4,5))
      }
    }
  }
  let capture(content)={
    show figure.where(kind:table):set figure(alt:"Table supplied at end")
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<ssr-table>])
      block(width:100%,align(center,[\[Table #n about here\]]))
    }
    show table:t=>{
      pdf.artifact([#metadata((n:none,body:t,title:none,note:none,translated:none,footnotes:none))<ssr-table>])
      block([\[Table about here\]])
    }
    content
  }
  let replay()=context{
    for x in query(<ssr-table>).map(m=>m.value){
      pagebreak(weak:true)
      if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[Table #x.n.] #x.title])}
      x.body;x.note;x.translated;x.footnotes
    }
  }
  title()
  if mode=="title-page"{identity();ack();bios();return}
  identity();abstract()
  capture({oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables");sec("confidentiality",[Confidentiality]);appendix()})
  ack()
  if not named{sec("ai-disclosure-blind",[AI disclosure])}
  if named{bios()}
  refs()
  replay()
}
