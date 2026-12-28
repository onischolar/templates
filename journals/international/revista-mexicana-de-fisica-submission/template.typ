#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"en").split("-").first()
  let tr(es,en)=if l=="es"{es}else{en}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let other-title=tr(m("title_en"),m("title_es"))
  let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:64.8pt,right:43.2pt,top:60pt,bottom:54pt),numbering:"1",number-align:bottom+center,header:if mode=="main"{text(size:9pt)[#m("subject")#h(1fr)  #m("journal_name",default:"Revista Mexicana de Física")]}else{none})
  set text(font:latin-serif,size:10pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:15pt,all:true),leading:2pt,spacing:2pt)
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:11pt,below:5pt,sticky:true)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"I")
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      let cap=if has(p.title){block(width:100%,above:5pt,below:5pt,sticky:p.kind==table,[
        #set text(size:9pt)
        #set par(first-line-indent:0pt,justify:false)
        #smallcaps(p.number). #p.title
      ])}else{none}
      if p.kind==table{cap;p.body}else{p.body;cap}
      if has(p.translated){block(width:100%,p.translated)}
      if has(p.note){block(width:100%,text(size:9pt,p.note))}
      if has(p.footnotes){p.footnotes}
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt)
  show footnote.entry:set text(size:8pt)
  let front()={
    show footnote:f=>context [ (#tr([Nota:],[Note:]) #f.body)]
    show footnote.entry:none
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:5pt)
    block(width:100%,sticky:true,above:0pt,below:9pt,align(center,text(size:14.3pt,weight:"bold",title)))
    if has(other-title) and other-title!=title{block(width:100%,align(center,text(size:11pt,weight:"bold",other-title)))}
    if people.len()>0{
      let units=people.map(af).flatten().dedup()
      block(width:100%,align(center,{
        for (i,a) in people.enumerate(){
          if i>0{[, ]}
          a.name
          if af(a).len()>0{super(af(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        }
      }))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #emph(u)]))}
      let emails=people.map(a=>a.at("email",default:"")).filter(has)
      if emails.len()>0{block(width:100%,align(center,emails.join("; ")))}
      if has(m("correspondence")){block(width:100%,align(center,m("correspondence")))}
      for a in people{
        if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
      }
    }
    {
      set text(size:9pt)
      set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:5pt)
      if has(s("abstract")){s("abstract");parbreak()}
      let ks=m("keywords_list",default:())
      if ks.len()>0{block(width:100%)[#emph(tr([Descriptores:],[Keywords:])) #ks.join("; ")]}
      let a=tr(s("abstract-en"),s("abstract-es"))
      let k=tr(m("keywords_en_list",default:()).join("; "),m("keywords_es"))
      if has(a){
        block(width:100%,above:8pt,text(lang:tr("en","es"),a))
      }
      if has(k){block(width:100%)[#emph(tr([Keywords:],[Descriptores:])) #k]}
    }
  }
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="graphical-abstract"{
    block(width:100%,align(center,strong(title)))
    heading(numbering:none,tr([Resumen gráfico],[Graphical abstract]))
    s("graphical-abstract")
  }else if mode=="cover-letter"{
    block(width:100%,align(center,strong(title)))
    if not blind{
      field(tr([Carta al editor],[Cover letter]),s("cover-letter"))
      if has(s("cover-letter")){
        v(16mm)
        line(length:65%,stroke:.5pt)
        block(width:100%)[#tr([Firma del autor de correspondencia:],[Corresponding author’s signature:]) #m("correspondence")]
      }
    }
  }else if not has(s("body")) and not has(s("bibliography")) and not has(s("appendix")) and not has(s("figures")) and not has(s("tables")) and not (has(s("conclusions")) or has(s("acknowledgements")) or has(s("funding")) or has(s("data-availability")) or has(s("conflict-of-interest")) or has(s("ai-disclosure"))){
    front()
    if has(s("graphical-abstract")){block(width:100%,tr([El resumen gráfico se incluye en su exportación independiente.],[The graphical abstract is included in its separate export.]))}
    if not blind and has(s("cover-letter")){block(width:100%,tr([La carta al editor se encuentra en su exportación propia.],[The cover letter is in its separate export.]))}
  }else{
    set page(columns:2)
    set columns(gutter:14.4pt)
    place(top,scope:"parent",float:true,clearance:10pt,front())
    s("body")
    s("figures")
    s("tables")
    field(tr([Conclusiones],[Conclusions]),s("conclusions"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding]),s("funding"))
      field(tr([Disponibilidad de datos],[Data availability]),s("data-availability"))
      field(tr([Conflictos de intereses],[Conflicts of interest]),s("conflict-of-interest"))
      field(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),s("ai-disclosure"))
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:12pt)
    }
    appendix()
    if has(s("graphical-abstract")){block(width:100%,tr([El resumen gráfico se incluye en su exportación independiente.],[The graphical abstract is included in its separate export.]))}
    if not blind and has(s("cover-letter")){block(width:100%,tr([La carta al editor se encuentra en su exportación propia.],[The cover letter is in its separate export.]))}
  }
}
