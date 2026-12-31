#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(quote-inset: (left: if meta.lang_code == "pt" { 1cm } else { 1.5cm }))
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let mode=g("document_part",d:"main")
  let typed=g("article_type",d:"empirical")
  let secondary-lang=if lang=="en"{g("secondary_language",d:"pt")}else{"en"}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show quote.where(block:true):set text(size:10pt)

  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let notice(x)=block(width:100%,text(style:"italic",x))
  let title(x)=if has(x){block(width:100%,align(center,strong(x)))}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let identity()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("email",default:"")){linebreak();a.email}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}]
    }
  }
  let attrs=(
    objective:tr([Objetivo],[Objective],[Objetivo]),
    theory:tr([Abordagem teórica],[Theoretical approach],[Enfoque teórico]),
    method:tr([Método],[Methods],[Métodos]),
    result:tr([Resultados],[Results],[Resultados]),
    conclusion:tr([Conclusões],[Conclusions],[Conclusiones]),
    thesis:tr([Tese],[Thesis],[Tesis]),
    proposal:tr([Proposta],[Proposal],[Propuesta]),
    provocation:tr([Provocação],[Provocation],[Provocación]),
  )
  let required=if typed=="empirical"{("objective","theory","method","result","conclusion")}
    else if typed=="essay"{("objective","thesis","conclusion")}
    else if typed=="methodological"{("objective","proposal","conclusion")}
    else if typed=="provocation"{("objective","provocation","conclusion")}
    else if typed=="technological"{("objective","method","result","conclusion")}
    else{()}
  let primary-abstract()={
    let filled=attrs.keys().any(k=>has(s("abstract-"+k)))
    if typed!="executive" or has(s("abstract")) or filled{
      heading(numbering:none,tr([Resumo],[Abstract],[Resumen]))
      for k in required{
        block(width:100%)[#strong(attrs.at(k)) — #if has(s("abstract-"+k)){s("abstract-"+k)}else{tr([Não preenchido.],[Not provided.],[No indicado.])}]
      }
      let extras=attrs.keys().filter(k=>k not in required and has(s("abstract-"+k)))
      if extras.len()>0{
        if mode=="complete"{
          notice(tr([Campos não exigidos para este tipo de manuscrito:],[Fields not required for this manuscript type:],[Campos no exigidos para este tipo de manuscrito:]))
          for k in extras{block(width:100%)[#strong(attrs.at(k)) — #s("abstract-"+k)]}
        }else{notice(tr([Os campos de resumo não exigidos para este tipo de manuscrito estão na exportação completa para conferência.],[Extra abstract fields for other manuscript types are in the Complete proof export.],[Los campos de resumen no exigidos para este tipo se encuentran en la exportación completa.]))}
      }
      if has(s("abstract")){
        if filled{
          if mode=="complete"{notice(tr([Texto adicional do resumo: integre-o às seções acima.],[Additional abstract text: integrate it with the structured sections above.],[Texto adicional del resumen: intégralo en las secciones anteriores.]));s("abstract")}
          else{notice(tr([O texto adicional está na exportação completa; integre-o aos campos estruturados antes de submeter.],[Additional abstract text is in the Complete proof export; integrate it into the structured fields before submission.],[El texto adicional figura en la exportación completa; intégralo antes de enviar.]))}
        }else{
          if required.len()>0{notice(tr([Divida o texto do resumo nos campos estruturados antes de submeter.],[Divide the abstract text into the structured fields before submission.],[Divida el resumen en los campos estructurados antes de enviar.]))}
          s("abstract")
        }
      }
      if meta.keywords_list.len()>0{block(width:100%)[#strong(tr([Palavras-chave:],[Keywords:],[Palabras clave:])) #meta.keywords_list.join("; ")]}
    }
  }
  let secondary()={
    for lc in ("pt","en","es").filter(x=>x!=lang){
      let a=s("abstract-"+lc)
      let kw=g("keywords_"+lc)
      if (has(a) or has(kw)) and (lc==secondary-lang or mode=="complete"){
        heading(numbering:none,if lc=="pt"{[Resumo]}else if lc=="es"{[Resumen]}else{[Abstract]})
        if has(a){a}
        if has(kw){block(width:100%)[#strong(if lc=="pt"{[Palavras-chave:]}else if lc=="es"{[Palabras clave:]}else{[Keywords:]}) #kw]}
      }
    }
    if ("pt","en","es").any(lc=>lc!=secondary-lang and lc!=lang and (has(s("abstract-"+lc)) or has(g("title_"+lc)) or has(g("keywords_"+lc)))) and mode!="complete"{
      notice(tr([As demais traduções estão na exportação completa para conferência.],[Other translations are in the Complete proof export.],[Las demás traducciones figuran en la exportación completa.]))
    }
    if has(s("abstract-"+lang)){
      if mode=="complete"{notice(tr([Resumo adicional no mesmo idioma:],[Additional abstract in the same language:],[Resumen adicional en el mismo idioma:]));s("abstract-"+lang)}
      else{notice(tr([Resumo adicional no mesmo idioma disponível na exportação completa.],[An additional abstract in the same language is in the Complete proof export.],[El resumen adicional en el mismo idioma figura en la exportación completa.]))}
    }
  }
  let cover()={
    title(tr([Carta de apresentação],[Cover letter],[Carta de presentación]))
    title(meta.title)
    if named{
      identity()
      sec("cover-letter",tr([Carta],[Letter],[Carta]))
      sec("author-contributions",tr([Contribuições CRediT],[CRediT contributions],[Contribuciones CRediT]))
      sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
      sec("author-bio",tr([Biografia],[Biography],[Biografía]))
      if has(s("funding")){notice(tr([Informe este financiamento somente no campo próprio do ScholarOne.],[Enter this funding only in the designated ScholarOne field.],[Indique esta financiación solo en el campo correspondiente de ScholarOne.]));s("funding")}
      heading(numbering:none,tr([Declaração de ciência aberta],[Open Science Statement],[Declaración de ciencia abierta]))
      if has(s("open-science")){s("open-science")}else{notice(tr([Declaração não preenchida.],[Statement not provided.],[Declaración no indicada.]))}
    }
  }
  if mode=="cover"{cover();return}
  title(meta.title)
  for lc in ("pt","en","es").filter(x=>x!=lang){if has(g("title_"+lc)) and (lc==secondary-lang or mode=="complete"){title(g("title_"+lc))}}
  if named{identity()}
  if typed!="case" and (has(s("body")) or has(s("abstract"))){primary-abstract();secondary()}
  {
    set par(first-line-indent:(amount:1.27cm,all:true))
    oni-run-in-headings(s("body"))
  }
  s("tables");s("figures")
  if has(s("appendix")){
    let material=s("appendix")
    let parts=if material.has("children"){material.children}else{(material,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:15.6pt,below:8.7pt,sticky:true,strong([#tr([Apêndice],[Appendix],[Apéndice]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  if has(s("teaching-notes")) or typed=="case"{
    heading(numbering:none,tr([Notas de ensino],[Teaching notes],[Notas docentes]))
    if typed=="case"{primary-abstract();secondary()}
    s("teaching-notes")
  }
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  sec("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario]))
  if mode=="complete"{if named{cover()}}
  else if named and ("cover-letter","open-science","acknowledgements","funding","author-contributions","author-bio").any(k=>has(s(k))){
    notice(tr([A carta e as informações da autoria estão na exportação da carta de apresentação; o financiamento deve ser informado no ScholarOne.],[The letter and author information are in the Cover letter export; funding belongs in the designated ScholarOne field.],[La carta y los datos de autoría están en la exportación de la carta; la financiación se informa en ScholarOne.]))
  }
  if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)
  }
}
