#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:1.25cm,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  let h-number(h)=context{if h.numbering!=none{strong([#numbering(h.numbering,..counter(heading).at(h.location()))#if h.depth==1{[.]} ])}}
  show heading:h=>block(width:100%,above:20.7pt,below:8.7pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:12pt,weight:"regular")
    h-number(h)
    if h.depth==1{strong(h.body)}else if h.depth==2{h.body}else{emph(h.body)}
  })
  set enum(numbering:"(1)")
  show enum:set block(above:20.7pt,below:20.7pt)
  show list:set block(above:20.7pt,below:20.7pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show quote.where(block:true):set block(above:20.7pt,below:20.7pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let paired(k,h)=if has(safe(k)){heading(numbering:none,outlined:false,h);safe(k);parbreak()}
  let correspondence()=if named{
    if au.len()>0 or has(s("correspondence")) or has(g("correspondence_address")){
      heading(numbering:none)[Address for correspondence]
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      for a in au{
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        block([#a.name#if units.len()>0{[; #units.join("; ")]}#if a.at("corresponding",default:false){[ (Corresponding author)]}])
        for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      }
      s("correspondence")
    }
  }
  let l(en,fr,de,es)=if meta.lang_code.starts-with("fr"){fr}else if meta.lang_code.starts-with("de"){de}else if meta.lang_code.starts-with("es"){es}else{en}
  let current=meta.lang_code
  let abs-en=(if current.starts-with("en"){s("abstract")}else{none},s("abstract-en")).filter(has).dedup()
  let abs-fr=(if current.starts-with("fr"){s("abstract")}else{none},s("abstract-fr")).filter(has).dedup()
  let abs-de=(if current.starts-with("de"){s("abstract")}else{none},s("abstract-de")).filter(has).dedup()
  let native-other=not current.starts-with("en") and not current.starts-with("fr") and not current.starts-with("de")
  let abstract()={
    if abs-en.len()>0{heading(numbering:none)[Abstract];{set text(lang:"en");abs-en.join(parbreak())}}
    if abs-en.len()==0 and has(s("abstract")){
      if current.starts-with("fr"){heading(numbering:none)[Résumé];s("abstract")}
      else if current.starts-with("de"){heading(numbering:none)[Zusammenfassung];s("abstract")}
      else if native-other{heading(numbering:none)[Resumen];s("abstract")}
    }
    if meta.keywords_list.len()>0{block([*#l("Keywords","Mots-clés","Schlüsselwörter","Palabras clave"):* #meta.keywords_list.join("; ")])}
  }
  let affiliations()=if named{
    set par(first-line-indent:0pt)
    for a in au{block(strong(a.name));for u in a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup(){block(u)}}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20.7pt,below:lead,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let capture(x,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,body:body,caption:caption,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<dia-image>])
      if not only{block(width:100%,above:6pt,below:6pt,[Figure #n#if caption!=none{[. #caption]} (figure supplied separately.)]);if p!=none{p.note;p.translated;p.footnotes}}
    }
    show image:i=>pdf.artifact([#metadata((n:none,body:i,caption:none,note:none,translated:none,footnotes:none))<dia-image>])
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(table).or(line).or(rect):none
      show figure.where(kind:table):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dia-hidden-note>])}
      pdf.artifact(x)
    }else{x}
  }
  let content()={s("body");s("tables");s("figures")}
  if mode=="figures"{
    set page(numbering:none)
    set footnote.entry(separator:none)
    show footnote.entry:f=>context{if not query(<dia-hidden-note>).any(m=>m.value==f.note.location()){f}}
    capture({content();appendix()},only:true)
    context{
      for (i,x) in query(<dia-image>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.caption!=none{block(width:100%,above:6pt,[Figure #x.n. #x.caption])}
        x.note;x.translated;x.footnotes
      }
    }
    return
  }
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if mode=="title"{title();affiliations();correspondence();return}
  if mode=="cover"{title();if named{affiliations();sec("cover-letter",[Cover letter])};return}
  title();affiliations();abstract();content()
  sec("funding",[Funding],allow:named)
  sec("acknowledgements",[Acknowledgements],allow:named)
  sec("author-contributions",[Author contributions],allow:named)
  paired("competing-interests",[Competing interests])
  paired("data-availability",[Data availability])
  paired("ai-declaration",[AI use declaration])
  sec("notes",[Notes])
  sec("abbreviations",[Abbreviations])
  refs();appendix()
  let end-fr=if abs-en.len()==0 and current.starts-with("fr"){(s("abstract-fr"),).filter(has).filter(x=>x!=s("abstract"))}else{abs-fr}
  let end-de=if abs-en.len()==0 and current.starts-with("de"){(s("abstract-de"),).filter(has).filter(x=>x!=s("abstract"))}else{abs-de}
  if native-other and abs-en.len()>0 and has(s("abstract")){heading(numbering:none)[Resumen];s("abstract")}
  if end-fr.len()>0{heading(numbering:none)[Résumé];{set text(lang:"fr");end-fr.join(parbreak())}}
  if end-de.len()>0{heading(numbering:none)[Zusammenfassung];{set text(lang:"de");end-de.join(parbreak())}}
  correspondence()
  if mode=="complete"{sec("supplement",[Supplementary material]);sec("cover-letter",[Cover letter],allow:named)}
  else{if has(s("supplement")){block([Supplementary material is supplied separately.])};if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}}
}
