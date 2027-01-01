#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let key(k)=if named{k}else{k+"-blind"}
  let fr=meta.lang_code.starts-with("fr")
  let L(en,fr-text)=if fr{fr-text}else{en}
  let venue="Canadian Slavonic Papers / Revue canadienne des slavistes"
  let marked=a.filter(x=>x.at("corresponding",default:false))
  let fallback=a.find(x=>has(x.at("email",default:"")))
  let corr(x)=x in marked or (marked.len()==0 and fallback==x)
  let units(x)=x.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:if fr{"fr"}else{"en"},region:"CA",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:1em,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(style:"italic",weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let table-notes(body)=context{
    let start=here()
    counter("can-slav-table-note").update(0)
    {
      show footnote:f=>{
        counter("can-slav-table-note").step()
        context{let mark=numbering("a",counter("can-slav-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<can-slav-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<can-slav-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<can-slav-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let part(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let title()={
    block(width:100%,below:12pt,strong(meta.title))
    if has(meta.at("subtitle",default:"")){block(width:100%,below:6pt,meta.subtitle)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:4pt)
    for x in a{
      block(width:100%,below:4pt,{
        strong(x.name);if corr(x){[ (#L("Corresponding author","Auteur correspondant"))]};parbreak()
        for u in units(x){u;parbreak()}
        for k in ("department","location","address","email","orcid"){
          let v=x.at(k,default:"");if has(v){v;parbreak()}
        }
      })
    }
  }
  let abstract()={
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){heading(numbering:none,L([Abstract],[Résumé]));for k in ab{if present(k){s(k);parbreak()}}}
    if meta.keywords_list.len()>0{block(width:100%,[*#L([Keywords:],[Mots-clés :])* #meta.keywords_list.join("; ")])}
  }
  let author-information(include-identity:true)={
    if include-identity{identity()}
    if named{part(L([Acknowledgments],[Remerciements]),"acknowledgements")}
    for (label,k) in ((L([Funding],[Financement]),"funding"),(L([Author contributions],[Contributions des auteurs]),"author-contributions"),(L([Competing interests],[Conflits d’intérêts]),"competing-interests"),(L([Ethics],[Éthique]),"ethics"),(L([Consent],[Consentement]),"consent"),(L([Data availability],[Disponibilité des données]),"data-availability"),(L([Materials availability],[Disponibilité des matériaux]),"materials-availability"),(L([Code availability],[Disponibilité du code]),"code-availability")){
      part(label,key(k))
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,L([Bibliography],[Bibliographie]))
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:4pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Methodology],[Méthodes],[Méthodologie],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none,L([AI use declaration],[Déclaration d’utilisation de l’IA]));s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Appendix],[Annexe]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,strong([#L("Appendix","Annexe") #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let capture(content,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<can-slav-art>])
        if not source-only{block(width:100%,align(center,[#text("[")#f.supplement #if n!=none{n} #L("near here","près d’ici")#text("]")]))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:L([Table],[Tableau]),body:t,title:none,translated:none,note:none,footnotes:[]))<can-slav-art>]);if not source-only{block([#L("[Table near here]","[Tableau près d’ici]")])}}
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(content)
    }else{content}
  }
  let art(kind)=context{
    for (i,r) in query(<can-slav-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0 or mode not in ("figures","tables"){pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none{r.title}])}
      if kind==table{table-notes(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title();block(venue);identity()
    heading(numbering:none,L([Supplementary material],[Matériel supplémentaire]))
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part(L([Supplementary captions],[Légendes supplémentaires]),"supplementary-caption")
  }
  if mode=="title"{title();if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]};author-information();return}
  if mode=="cover"{title();identity();if named{part(L([Cover letter],[Lettre de présentation]),"cover-letter")};return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){
    capture({for k in ("body","figures","tables","appendix"){only-art(s(k))}},source-only:true)
    art(if mode=="figures"{image}else{table})
    part(if mode=="figures"{L([Figure legends],[Légendes des figures])}else{L([Table legends],[Légendes des tableaux])},if mode=="figures"{"figure-legends"}else{"table-legends"})
    return
  }
  title();if named{identity()};if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
  abstract();counter(footnote).update(0)
  part(L([List of symbols],[Liste des symboles]),"symbols")
  capture({body();s("figures");s("tables");appendix()})
  part(L([Additional notes],[Notes supplémentaires]),"notes")
  author-information(include-identity:false)
  refs();art(table);part(L([Table legends],[Légendes des tableaux]),"table-legends");art(image);part(L([Figure legends],[Légendes des figures]),"figure-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block(L([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.]))}
  if mode!="complete" or not present("supplement"){part(L([Supplementary captions],[Légendes supplémentaires]),"supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{part(L([Cover letter],[Lettre de présentation]),"cover-letter")}else{block(L([The cover letter accompanies the submission separately.],[La lettre de présentation accompagne le manuscrit séparément.]))}}
}
