#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],(),[ ])
  let es=m("lang_code",d:"es")=="es"
  let tr(en,sp)=if es{sp}else{en}
  let mode=m("document_mode",d:"main")
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:tr("en","es"))
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:12.7mm)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Cuadro]))
  let caption(kind,n,title)=if has(n) or has(title){block(width:100%,sticky:true,above:6pt,below:6pt,strong([#n. #title]))}
  let art(kind,n,b,t,x,note,fn)={
    caption(kind,n,t)
    if kind==table{b}else{align(center,b)}
    if has(x){block(width:100%,x)}
    if has(note){block(width:100%,text(size:10pt,note))}
    if has(fn){fn}
  }
  show: oni-figures.with(layout:p=>art(p.kind,p.number,p.body,p.title,p.translated,p.note,p.footnotes))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:if n!=none{[#f.supplement #n]},body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<pde-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<pde-art>])
    show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<pde-source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<pde-source-note>).any(m=>m.value==e.note.location()){e}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Anexo]) #counter(heading).display("A"). #h.body])
    }
    let doc=s("appendix")
    let parts=doc.at("children",default:(doc,))
    if not parts.any(it=>it.func()==heading and it.depth==1){heading(level:1,outlined:true,[])}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    doc
  }
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    set par(first-line-indent:0pt)
    align(center,strong(meta.title))
    context{
      for (i,a) in query(<pde-art>).map(x=>x.value).filter(x=>x.kind==if mode=="tables"{table}else{image}).enumerate(){
        if i>0{pagebreak(weak:true)}
        art(a.kind,a.num,a.body,a.title,a.translated,a.note,a.footnotes)
      }
    }
    capture({s("body");s("figures");s("tables");appendix()})
  }else{
    block(width:100%,sticky:true,align(center,strong(meta.title)))
    for a in people{
      block(width:100%,align(center,[
        #a.name
        #for u in a.at("affiliation_list",default:()){linebreak();u.name}
        #if has(a.at("email",default:"")){linebreak();a.email}
      ]))
    }
    set par(first-line-indent:0pt)
    if has(s("abstract")){block(width:100%,[ #strong(tr([Abstract.],[Resumen.])) #s("abstract") ])}
    if meta.keywords_list.len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #meta.keywords_list.join("; ")]}
    if has(m("jel")){block(width:100%)[#strong(tr([JEL Classification:],[Clasificación JEL:])) #m("jel")]}
    {
      set par(first-line-indent:12.7mm)
      s("body")
      s("figures")
      s("tables")
      appendix()
    }
    if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none,tr([Acknowledgments],[Agradecimientos]));s("acknowledgements")}
    if has(s("ai-disclosure")){heading(numbering:none,tr([Declaration on the use of artificial intelligence],[Declaración sobre el uso de inteligencia artificial]));s("ai-disclosure")}
    if has(s("bib_manual")) or slots.bib_entries.len()>0{
      heading(numbering:none,tr([References],[Bibliografía]))
      set par(first-line-indent:0pt)
      s("bib_manual")
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:12.7mm,leading:15.6pt,entry-spacing:15.6pt)
    }
  }
}
