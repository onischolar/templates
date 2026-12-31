#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { ("ai-disclosure","ethics","data-availability").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_mode",d:"main")
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:7pt) if mode=="main" and m("line_numbers",d:true)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:8.7pt,below:8.7pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:8.7pt,upper(h.body))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show: oni-figures
  set table(align:left+top,inset:(x:5pt,y:3pt),stroke:(x,y)=>if y==0{(bottom:.5pt)}else{none})
  show table:t=>align(center,t)
  show table.cell:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:7.25pt)
  set math.equation(numbering:"(1)")
  let field(label,c,level:1)=if has(c){heading(level:level,numbering:none,label);c;parbreak()}
  let addr(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
  let units=people.map(addr).flatten().dedup()
  let corr=if has(m("corresponding_author")){people.find(a=>a.name==m("corresponding_author"))}else{people.find(a=>a.at("corresponding",default:false))}
  let corr=if corr==none and people.len()>0{people.first()}else{corr}
  let corrmail=if has(m("corresponding_email")){m("corresponding_email")}else if corr!=none{corr.at("email",default:"")}else{""}
  let title-page()={
    align(center,strong(meta.title))
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>{
        let ms=addr(a).map(u=>numbering("a",units.position(v=>v==u)+1))
        [#a.name#if ms.len()>0{super(ms.join(","))}#if corr!=none and a.name==corr.name{if has(corrmail){footnote(numbering:_=>"*",[Corresponding author: #corrmail])}else{super("*")}}]
      }).join(", ")))
      for (i,u) in units.enumerate(){block(width:100%)[#super(numbering("a",i+1)) #u]}
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,num:if n!=none{[#f.supplement #n]},body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ajvs-art>])
  }
  let bare(t)=pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<ajvs-art>])
  let collect(c,quiet:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:bare
    if quiet{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ajvs-source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  show footnote.entry:e=>context if not query(<ajvs-source-note>).any(x=>x.value==e.note.location()){e}
  let deferred(kind)=context{
    for (i,a) in query(<ajvs-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if mode in ("main","complete") or i>0{pagebreak(weak:true)}
      let cap=if has(a.num) or has(a.title){block(width:100%,sticky:kind==table,above:4pt,below:6pt,[#strong(a.num). #a.title])}
      if kind==table{cap;a.body}else{align(center,a.body);cap}
      if has(a.translated){block(width:100%,a.translated)}
      if has(a.note){block(width:100%,a.note)}
      if has(a.footnotes){a.footnotes}
    }
  }
  let supplement()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
      }
      let doc=s("appendix")
      let parts=doc.at("children",default:(doc,))
      if not parts.any(it=>it.func()==heading and it.depth==1){heading(level:1,[])}
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
      doc
    }
    field([Supplementary material],s("supplementary"))
  }
  let declarations()={
    if has(s("ethics")) or has(s("competing-interests")) or has(s("data-availability")) or has(s("author-contributions")) or has(s("funding")) or has(s("acknowledgements")) or has(s("ai-disclosure")){
      heading(numbering:none,[Declarations])
      field([Competing Interests Statement],s("competing-interests"),level:2)
      field([Ethics Statement],s("ethics"),level:2)
      field([Data availability statement],s("data-availability"),level:2)
      if not blind{
        field([Author Contributions],s("author-contributions"),level:2)
        field([Funding],s("funding"),level:2)
        field([Acknowledgments],s("acknowledgements"),level:2)
      }
      field([Declaration on the use of AI-assisted tools],s("ai-disclosure"),level:2)
    }
  }
  if mode=="cover-letter"{
    title-page()
    if has(s("cover-letter")){field([Cover letter],s("cover-letter"))}
  }else if mode=="supplement"{
    align(center,strong(meta.title))
    supplement()
  }else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    align(center,strong(meta.title))
    collect({s("body");s("tables");s("figures")},quiet:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{field([Figure legends],s("figure-legends"))}
  }else{
    title-page()
    if has(s("abstract")) or meta.keywords_list.len()>0{
      pagebreak(weak:true)
      field([Abstract],s("abstract"))
      if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join(", ")]}
    }
    if has(s("body")){pagebreak(weak:true);collect(s("body"))}
    collect({s("tables");s("figures")},quiet:true)
    declarations()
    if has(s("bib_manual")) or slots.bib_entries.len()>0{
      heading(numbering:none,[References])
      s("bib_manual")
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
    }
    deferred(table)
    deferred(image)
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%)[Supplementary material is submitted separately. Select Export file → Supplement.]}
    }
    if has(s("cover-letter")) and not blind{
      if mode=="complete"{pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
      else{block(width:100%)[The cover letter is available as its own file. Select Export file → Cover letter.]}
    }
  }
}
