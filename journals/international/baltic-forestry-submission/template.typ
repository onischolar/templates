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
  set par(justify:false,leading:8.7pt,spacing:8.7pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="manuscript" and m("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:("Arial",)+latin-sans,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    if has(title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", ", last:" and "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
    if not blind and has(m("correspondence_phone")){block(width:100%,[Tel.: #m("correspondence_phone")])}
    
  }
  let abstracts()={
    if has(s("abstract")){
      block(width:100%,sticky:true,strong[Abstract])
      if mode=="manuscript"{
        show figure.where(kind:image).or(figure.where(kind:table)):f=>[\[Figures and tables are not permitted in the abstract. Their content is preserved in the Complete copy.\]]
        show table:t=>pdf.artifact([\[Tables are not permitted in the abstract. See the Complete copy.\]])
        show math.equation:e=>[\[Equations are not permitted in the abstract. See the Complete copy.\]]
        show quote:q=>[\[Quotations are not permitted in the abstract. See the Complete copy.\]]
        s("abstract")
      }else{s("abstract")}
      parbreak()
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Key words:] #ks.join(", ")])}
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
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bf-art>])
      if not source-only{
        block(width:100%,align(left,if f.kind==table{[\[Insert #f.supplement #n here; the table is collected at the end of the manuscript.\]]}else{[\[Insert #f.supplement #n here; the figure is collected at the end of the manuscript.\]]}))
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<bf-art>#if not source-only{block(width:100%,align(left,[\[This table is included at the end of the manuscript.\]]))}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bf-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<bf-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false,figure-only:false)=context{
    for (i,item) in query(<bf-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or (kind==table and mode=="manuscript")) and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);if figure-only{block(width:100%,strong(item.num))}else{cap}}
      if not figure-only and has(item.translated){block(width:100%,item.translated)}
      if not figure-only and has(item.note){block(width:100%,item.note)}
      if not figure-only and has(item.footnotes){item.footnotes}
    }
  }
  let source()={s("body");s("figures");s("tables");appendix()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6mm)}
    else{s("bib_manual")}
  }
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    title-page()
    replay(if mode=="figures"{image}else{table})
    capture({s("abstract");source()},source-only:true)
  }else if mode=="cover-letter"{
    title-page()
    field([Cover letter],s("cover-letter"))
  }else if mode=="supplement"{
    title-page()
    field([Supplementary material],s("supplement"))
  }else{
    title-page()
    abstracts()
    if mode=="complete"{source()}else{capture(source())}
    if not blind{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
    }
    refs()
    if mode=="complete"{
      field([Supplementary material],s("supplement"))
      if not blind{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("supplement")){block(width:100%,[The supplementary material is included in the separate Supplement export.])}
      context if query(<bf-art>).any(v=>v.value.kind==image){
        pagebreak(weak:true)
        heading(numbering:none,[Figure captions])
        replay(image,legends:true)
        pagebreak(weak:true)
        replay(image,figure-only:true)
      }
      context if query(<bf-art>).any(v=>v.value.kind==table){replay(table)}
    }
  }
}
