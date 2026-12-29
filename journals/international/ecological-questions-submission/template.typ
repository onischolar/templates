#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  let lang="en"
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let leading=if m("line_spacing",default:"1.5")=="2"{15.6pt}else{8.7pt}
  set par(justify:false,leading:leading,spacing:leading)
  show quote.where(block:true):set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:leading,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    if has(title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
    if not blind and has(m("correspondence_phone")) and mode=="cover-letter"{block(width:100%,[Tel.: #m("correspondence_phone")])}
    if not blind and has(m("correspondence_fax")) and mode=="cover-letter"{block(width:100%,[Fax: #m("correspondence_fax")])}
  }
  let abstracts()={
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Keywords:] #ks.join(", ")])}
    field([Abstract],s("abstract"))
    field([Abbreviations],s("abbreviations"))
    field([Nomenclature],s("nomenclature"))
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<eq-art>])
      if not source-only{
        block(width:100%,if f.kind==table{[\[Insert #f.supplement #n here; the table is included at the end of the manuscript.\]]}else{[\[Insert #f.supplement #n here; the figure is included at the end of the manuscript.\]]})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<eq-art>#if not source-only{block(width:100%,[\[This table is included at the end of the manuscript.\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eq-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if (mode not in ("tables","figures") or not query(<eq-source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<eq-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let source()={s("body");s("tables");s("figures");appendix()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:6mm)}
    else{s("bib_manual")}
  }
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title-page()
    replay(if mode=="tables"{table}else{image})
    capture({abstracts();source()},source-only:true)
  }else if mode=="cover-letter"{
    title-page()
    field([Cover letter],s("cover-letter"))
  }else if mode=="supplement"{
    title-page()
    field([Supplementary material],s("supplement"))
  }else{
    title-page()
    if mode=="complete"{abstracts()}else{capture(abstracts())}
    if mode=="complete"{s("body");s("tables");s("figures")}else{capture({s("body");s("tables");s("figures")})}
    if not blind{
      field([Funding],s("funding"))
      field([Acknowledgements],s("acknowledgements"))
    }
    refs()
    if mode=="complete"{
      appendix()
      field([Supplementary material],s("supplement"))
      if not blind and (has(s("cover-letter")) or has(m("correspondence_phone")) or has(m("correspondence_fax"))){
        pagebreak(weak:true)
        field([Cover letter],s("cover-letter"))
        if has(m("correspondence_phone")){block(width:100%,[Tel.: #m("correspondence_phone")])}
        if has(m("correspondence_fax")){block(width:100%,[Fax: #m("correspondence_fax")])}
      }
    }else{
      capture(appendix())
      if has(s("supplement")){block(width:100%,[The supplementary material is included in the separate Supplement export.])}
      context if query(<eq-art>).any(v=>v.value.kind==table){
        pagebreak(weak:true)
        replay(table)
      }
      context if query(<eq-art>).any(v=>v.value.kind==image){
        pagebreak(weak:true)
        replay(image)
      }
    }
  }
}
