#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let l=m("lang_code",default:"es")
  let tr(es,en,fr,pt)=if l=="en"{en}else if l=="fr"{fr}else if l=="pt"{pt}else{es}
  let people=if blind{()}else{m("authors",default:())}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0.5in,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set block(inset:(left:0.5in))
  show quote.where(block:true):set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figure],[Figura]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Tableau],[Quadro]),numbering:"1")
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let keywords(label,value)=if value.len()>0{block(width:100%,[#strong[#label:] #value.join("; ")])}
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let ncounter=counter("resu-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context {
    ncounter.step()
    context{
      let i=ncounter.get().first()
      [#metadata((index:i,body:n.body))<resu-endnote-record>#link(label("resu-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let notes=query(<resu-endnote-record>).map(v=>v.value)
    if notes.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Notas],[Notes],[Notes],[Notas]))
      for n in notes{
        block(width:100%,[#metadata(none)#label("resu-endnote-"+str(n.index)) #super(str(n.index)) #n.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<resu-art>])
    block(width:100%,align(left,tr([Insertar #f.supplement #lab aquí.],[Insert #f.supplement #lab here.],[Insérer #f.supplement #lab ici.],[Inserir #f.supplement #lab aqui.])))
  }
  let replay(kind)=context{
    for item in query(<resu-art>).map(m=>m.value).filter(v=>v.kind==kind){
      pagebreak(weak:true)
      let cap=if item.lab!=none{block(width:100%,sticky:kind==table,[#strong[#item.supplement #item.lab.] #if has(item.title){item.title}])}
      if kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){item.translated}
      if has(item.note){item.note}
      if has(item.footnotes){item.footnotes}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#tr([Anexo],[Appendix],[Annexe],[Anexo]) #numbering("A.1",..n.pos())],supplement:tr([Anexo],[Appendix],[Annexe],[Anexo]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  {
    set par(first-line-indent:0pt,justify:false)
    title(m("title"))
    title(m("title_en"))
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>a.name).join(", ")))
      for a in people{
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
        if has(a.at("email",default:"")){a.email;parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      }
    }
    field([Resumen],s("abstract"))
    keywords([Palabras clave],m("keywords_list",default:()))
    if has(s("abstract-en")){field([Abstract],text(lang:"en",s("abstract-en")))}
    keywords([Keywords],m("keywords_en_list",default:()))
  }
  {
    show figure:f=>if f.kind in (image,table){record(f)}else{f}
    show table:t=>pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Cuadro],[Table],[Tableau],[Quadro]),body:t,title:none,translated:none,note:none,footnotes:none))<resu-art>#tr([Insertar cuadro aquí.],[Insert table here.],[Insérer le tableau ici.],[Inserir quadro aqui.])])
    s("body")
    s("tables")
    s("figures")
  }
  if not blind{field(tr([Agradecimientos],[Acknowledgements],[Remerciements],[Agradecimentos]),s("acknowledgements"))}
  {
    show figure:f=>if f.kind in (image,table){record(f)}else{f}
    show table:t=>pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Cuadro],[Table],[Tableau],[Quadro]),body:t,title:none,translated:none,note:none,footnotes:none))<resu-art>#tr([Insertar cuadro aquí.],[Insert table here.],[Insérer le tableau ici.],[Inserir quadro aqui.])])
    appendix()
  }
  endnotes()
  if has(s("bibliography")){
    heading(numbering:none,tr([Referencias],[References],[Références],[Referências]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
  }
  replay(table)
  replay(image)
}
