#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es").split("-").first()
  let tr(es,en,pt,fr)=if l=="en"{en}else if l=="pt"{pt}else if l=="fr"{fr}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let langs=(l,..("es","en","pt","fr").filter(k=>k!=l))
  let titles=(es:if l=="es"{m("title")}else{m("title_es")},en:if l=="en"{m("title")}else{m("title_en")},pt:if l=="pt"{m("title")}else{m("title_pt")},fr:if l=="fr"{m("title")}else{m("title_fr")})
  let abs(k)=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys(k)=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_"+k)}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong[#h.body. ]
  show heading.where(level:5):h=>strong(emph[#h.body. ])
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela],[Tableau]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){block(width:100%,sticky:true,above:10pt,below:6pt,align(left,[
        #set par(first-line-indent:0pt)
        #strong(p.number) #linebreak() #emph(p.title)
      ]))}
      if has(p.translated){block(width:100%,align(left,emph(p.translated)))}
      p.body
      if has(p.note){block(width:100%,above:5pt,align(left,p.note))}
      p.footnotes
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
  let title-lines()={
    set par(first-line-indent:0pt)
    for k in langs{
      let t=titles.at(k,default:"")
      if has(t){block(width:100%,sticky:true,align(center,strong(text(lang:k,t))))}
    }
  }
  let authors()=if people.len()>0{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,align(center,a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){block(width:100%,align(center,u.name))}
      }
      if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    let labels=(es:[Resumen],en:[Abstract],pt:[Resumo],fr:[Résumé])
    let keylabels=(es:[Palabras clave:],en:[Keywords:],pt:[Palavras-chave:],fr:[Mots-clés :])
    for k in langs{
      set text(lang:k)
      let a=abs(k);let ks=keys(k)
      if has(a){heading(numbering:none,labels.at(k));a;parbreak()}
      if has(ks){block(width:100%)[#emph(keylabels.at(k)) #ks]}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix],[Apêndice],[Annexe]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,align(center,[#tr([Apéndice],[Appendix],[Apêndice],[Annexe]) #counter(heading).display("A") #h.body]))
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="declaration"{
    title-lines()
    authors()
    if not blind{
      field(tr([Declaración de originalidad],[Originality declaration],[Declaração de originalidade],[Déclaration d’originalité]),s("originality-declaration"))
      block(width:100%,tr([□ Originalidad y responsabilidad autoral. □ Titularidad de derechos y permisos. □ Ausencia de conflictos entre autores e instituciones.],[□ Originality and author responsibility. □ Copyright and permissions. □ No conflicts among authors and institutions.],[□ Originalidade e responsabilidade autoral. □ Direitos e permissões. □ Ausência de conflitos.],[□ Originalité et responsabilité. □ Droits et autorisations. □ Absence de conflits.]))
    }
  }else{
    title-lines()
    authors()
    abstracts()
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("figures")
    s("tables")
    field(tr([Conclusiones],[Conclusions],[Conclusões],[Conclusions]),s("conclusions"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos],[Remerciements]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento],[Financement]),s("funding"))
    }
    field(tr([Declaración sobre el uso de inteligencia artificial],[Declaration on AI use],[Declaração sobre o uso de inteligência artificial],[Déclaration sur l’utilisation de l’IA]),s("ai-disclosure"))
    field(tr([Declaración de conflictos de interés],[Conflict of interest statement],[Declaração de conflito de interesses],[Déclaration de conflits d’intérêts]),s("conflict-of-interest"))
    if not blind{
      field(tr([Contribución de autoría (CRediT)],[Author contributions (CRediT)],[Contribuições de autoria (CRediT)],[Contributions des auteurs (CRediT)]),s("author-contributions"))
      if has(s("originality-declaration")){block(width:100%,tr([La declaración de originalidad está en su exportación independiente.],[The originality declaration is in its separate export.],[A declaração de originalidade está na exportação própria.],[La déclaration d’originalité se trouve dans son exportation distincte.]))}
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências],[Références]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    appendix()
  }
}
