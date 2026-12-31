#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(quote-inset: (left: 1.27cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="pt"{pt}else if lang=="es"{es}else if lang=="fr"{fr}else{en}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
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
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)

  set footnote.entry(separator:[])
  show footnote.entry:e=>context{
    if not query(<art-note-origin>).any(q=>q.value==e.note.location()) and not query(<source-note-origin>).any(q=>q.value==e.note.location()){e}
  }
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
  let cover()={
    title(tr([Carta de apresentação],[Cover letter],[Carta de presentación],[Lettre de soumission]))
    title(meta.title)
    if named{
      identity()
      
      sec("cover-letter",tr([Carta],[Letter],[Carta],[Lettre]))
      sec("research-area",tr([Área de pesquisa],[Research area],[Área de investigación],[Domaine de recherche]))
      sec("originality",tr([Originalidade],[Originality],[Originalidad],[Originalité]))
      sec("ethics",tr([Ética],[Ethics],[Ética],[Éthique]))
      sec("author-contributions",tr([Contribuição dos autores],[Author contributions],[Contribuciones],[Contributions]))
      sec("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
      sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))
      sec("author-bio",tr([Biografia],[Biography],[Biografía],[Biographie]))
      sec("suggested-reviewers",tr([Revisores sugeridos],[Suggested reviewers],[Revisores sugeridos],[Évaluateurs suggérés]))
      sec("open-science",tr([Ciência aberta],[Open Science statement],[Ciencia abierta],[Science ouverte]))
      for a in authors{block(width:100%,above:24pt)[#line(length:50%)#linebreak()#a.name]}
    }
  }
  let abstracts()={
    for lc in ("pt","en","es","fr"){
      let a=if lc==lang and has(s("abstract")){s("abstract")}else{s("abstract-"+lc)}
      let t=if lc==lang{meta.title}else{g("title_"+lc)}
      let kw=if lc==lang{meta.keywords_list.join("; ")}else{g("keywords_"+lc)}
      if has(t) or has(a) or has(kw) or (has(s("body")) and lc in ("pt","en","es","fr")){
        
        heading(numbering:none,if lc=="pt"{[Resumo]}else if lc=="es"{[Resumen]}else if lc=="fr"{[Résumé]}else{[Abstract]})
        if has(a){a}else if has(s("body")){notice(tr([Resumo não preenchido.],[Abstract not provided.],[Resumen no indicado.],[Résumé non renseigné.]))}
        if has(kw){block(width:100%)[#strong(if lc=="pt"{[Palavras-chave:]}else if lc=="es"{[Palabras clave:]}else if lc=="fr"{[Mots-clés:]}else{[Keywords:]}) #kw]}
        if lc==lang and has(s("abstract")) and has(s("abstract-"+lc)) and s("abstract")!=s("abstract-"+lc){
          notice(tr([Resumo adicional no mesmo idioma:],[Additional abstract in the same language:],[Resumen adicional en el mismo idioma:],[Résumé supplémentaire dans la même langue :]))
          s("abstract-"+lc)
        }
      }
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References],[Referencias],[Références]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)
  }
  let appendix()=if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong([#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let art-label(k)=if k==table{tr([Tabela],[Table],[Tabla],[Tableau])}else{tr([Figura],[Figure],[Figura],[Figure])}
  let capture(body,source-only:false,tables:true,figures:true)={
    show figure:f=>context{
      if (f.kind==table and tables) or (f.kind==image and figures){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          notice(if mode=="complete"{tr([#art-label(f.kind) #n — veja ao final desta conferência.],[#art-label(f.kind) #n — see the end of this proof.],[#art-label(f.kind) #n — véase al final de esta revisión.],[#art-label(f.kind) #n — voir à la fin de cette vérification.])}else{tr([Inserir #art-label(f.kind) #n aqui — exporte os arquivos separados.],[Insert #art-label(f.kind) #n here — use the separate export.],[Insertar #art-label(f.kind) #n aquí — utilice la exportación separada.],[Insérer #art-label(f.kind) #n ici — utilisez l’export séparé.])})
        }
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([
      #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>]}
    ])
    if source-only{
      show text:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note-origin>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      place(top+left,pdf.artifact(hide(body)))
    }else{body}
  }
  let print-art(kind)=context{
    let rows=query(<submission-art>).map(q=>q.value).filter(x=>x.kind==kind)
    for (i,r) in rows.enumerate(){
      if i>0 or mode not in ("tables","figures"){pagebreak(weak:true)}
      if r.n!=none and kind==table{
        block(width:100%,sticky:true,above:6pt,below:6pt)[#art-label(kind) #r.n. #if r.title!=none{r.title}]
      }
      if kind==table{
        {
          show footnote:f=>context{
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata(f.location())<art-note-origin>])
            pdf.artifact([#metadata((i:i,n:n,body:f.body))<art-table-note>])
            super(str(n))
          }
          r.body
        }
        context for q in query(<art-table-note>).map(x=>x.value).filter(x=>x.i==i){
          block(width:100%,align(left,text(size:10pt)[#super(str(q.n)) #q.body]))
        }
      }else{
        {
          set figure(supplement:art-label(kind),numbering:_=>r.n,alt:r.alt)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(width:100%,align(left,r.note))}
      if r.footnotes!=none{r.footnotes}
    }
  }
  if mode=="cover"{cover();return}
  if mode=="abstracts"{for lc in ("pt","en","es","fr"){
    let t=if lc==lang{meta.title}else{g("title_"+lc)}
    if has(t){title(t)}else if has(s("body")){notice([#upper(lc) — #tr([Título não preenchido.],[Title not provided.],[Título no indicado.],[Titre non renseigné.])])}
  };abstracts();return}
  if mode in ("tables","figures"){
    capture({s("body");s("tables");s("figures");appendix()},source-only:true,tables:mode=="tables",figures:mode=="figures")
    print-art(if mode=="tables"{table}else{image})
    return
  }
  for lc in ("pt","en","es","fr"){
    let t=if lc==lang{meta.title}else{g("title_"+lc)}
    if has(t){title(t)}else if has(s("body")){notice([#upper(lc) — #tr([Título não preenchido.],[Title not provided.],[Título no indicado.],[Titre non renseigné.])])}
  }
  if named{identity()}
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  abstracts()
  {
    set par(first-line-indent:(amount:1.27cm,all:true))
    capture({oni-run-in-headings(s("body"));s("tables");s("figures");appendix()})
  }
  context if query(<submission-art>).any(q=>q.value.kind==table and q.value.n==none){
    notice(if mode=="complete"{tr([A tabela sem legenda está ao final desta conferência.],[The uncaptioned table is at the end of this proof.],[La tabla sin título está al final de esta revisión.],[Le tableau sans titre est à la fin de cette vérification.])}else{tr([A tabela sem legenda está na exportação de tabelas.],[The uncaptioned table is in the Separate tables export.],[La tabla sin título está en la exportación de tablas.],[Le tableau sans titre est dans l’export des tableaux.])})
  }
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses],[Conflits d’intérêts]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[Usage de l’IA]))
  sec("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario],[Matériel supplémentaire]))
  if mode=="complete"{if named{cover()}}
  else if named and ("cover-letter","research-area","funding","acknowledgements","author-contributions","ethics","open-science","originality","author-bio","suggested-reviewers").any(k=>has(s(k))){
    notice(tr([Os dados de autoria, área de pesquisa, agradecimentos e declarações estão na exportação da carta de apresentação.],[Author details, research area, acknowledgments and declarations are in the Cover letter export.],[Los datos de autoría, área de investigación, agradecimientos y declaraciones están en la carta de presentación.],[Les informations d’auteur, le domaine de recherche et les déclarations figurent dans l’export de la lettre de soumission.]))
  }
  refs()
  if mode=="complete"{print-art(table);print-art(image)}
}
