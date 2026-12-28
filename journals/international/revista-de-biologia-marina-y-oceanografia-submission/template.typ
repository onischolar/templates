#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-CL").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let article=m("article_type",default:"article")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:11.7pt,spacing:11.7pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let titlepage()={
    set par(first-line-indent:0pt)
    if has(m("short_title")){block(width:100%,m("short_title"))}
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    let other=if lang=="en"{m("title_es")}else{m("title_en")}
    if has(other) and other!=m("title"){block(width:100%,sticky:true,align(center,other))}
    let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(affs).flatten().dedup()
    if people.len()>0{
      block(width:100%,align(center,{
        for (i,a) in people.enumerate(){
          if i>0{[, ]}
          a.name
          super(affs(a).map(u=>str(units.position(x=>x==u)+1)).join(","))
        }
      }))
      for (i,u) in units.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
      for a in people{
        if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
      }
      if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let enkeys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let eskeys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    let esp()={
      field([Resumen],if has(es){text(lang:"es",es)})
      if has(eskeys){block(width:100%)[#strong[Palabras clave:] #eskeys]}
    }
    let eng()={
      field([Abstract],if has(en){text(lang:"en",en)})
      if enkeys.len()>0{block(width:100%)[#strong[Key words:] #enkeys.join(", ")]}
    }
    if article=="scientific-note"{
      eng()
      if has(es) or has(eskeys){
        if mode=="complete"{esp()}else{block(width:100%,tr([Las notas científicas publican solo el resumen y palabras clave en inglés. Consulte la versión española en la exportación Manuscrito completo.],[Scientific notes require only the English abstract and keywords. The Spanish version is in the Complete manuscript export.]))}
      }
    }else if lang=="en"{eng();esp()}else{esp();eng()}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#tr([Apéndice],[Appendix]) #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:n,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rbmo-art>])
      block(width:100%)[#f.supplement #n — #tr([véase al final del manuscrito.],[see the end of the manuscript.])]
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rbmo-art>
    ])
    content
  }
  let replay()=context{
    for kind in (table,image){
      for item in query(<rbmo-art>).map(x=>x.value).filter(x=>x.kind==kind){
        pagebreak(weak:true)
        let cap=block(width:100%,above:0pt,below:6pt,sticky:kind==table,{
          set par(first-line-indent:0pt,justify:false)
          let label=if kind==table{tr([Tabla],[Table])}else{tr([Figura],[Figure])}
          let trans=if kind==table{tr([Table],[Tabla])}else{tr([Figure],[Figura])}
          if has(item.num){strong[#label #item.num. #item.title]}
          if has(item.translated){[ \/ #trans #item.num. #item.translated]}
        })
        if kind==table{cap;item.body}else{align(center,item.body);cap}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  titlepage()
  if mode=="cover-letter"{if not blind{s("cover-letter")}}
  else if has(s("body")) or has(s("abstract")) or has(s("abstract-en")) or has(s("abstract-es")) or has(s("bibliography")){
    pagebreak(weak:true)
    front()
    capture(s("body"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements]),merge(s("acknowledgements"),s("funding")))
    }
    field(tr([Conflicto de intereses],[Conflict of interest]),if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
    if has(s("bibliography")){
      heading(numbering:none,tr([Literatura citada],[Literature cited]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    capture(appendices())
    capture(s("tables"))
    capture(s("figures"))
    replay()
    if not blind and has(s("cover-letter")){
      if mode=="complete"{pagebreak(weak:true);field(tr([Carta al editor],[Cover letter]),s("cover-letter"))}
      else{block(width:100%,tr([La carta al editor se incluye en la exportación Carta al editor.],[The cover letter is included in the Cover letter export.]))}
    }
  }
}
