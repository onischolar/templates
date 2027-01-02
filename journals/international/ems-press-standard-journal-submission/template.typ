#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let journal=(emss:"EMS Surv. Math. Sci.",cmh:"Comment. Math. Helv.",qt:"Quantum Topol.",aihpc:"Ann. Inst. H. Poincaré C Anal. Non Linéaire",aihpd:[Ann. Inst. H. Poincaré D#linebreak()Comb. Phys. Interact.],focm:"Found. Comput. Math.",jfg:"J. Fractal Geom.",jca:"J. Comb. Algebra",ifb:"Interfaces Free Bound.",ggd:"Groups Geom. Dyn.",jncg:"J. Noncommut. Geom.",jst:"J. Spectr. Theory",dm:"Doc. Math.",zaa:"Z. Anal. Anwend.").at(g("journal_layout",d:"emss"))
  let next=g("journal_layout",d:"emss") in ("ggd","jncg","jst","dm","aihpd")
  let large=g("journal_layout",d:"emss") in ("cmh","qt","jfg","jca","jst","aihpd")
  let multilingual=g("journal_layout",d:"emss") in ("dm","zaa")
  let msg(en,fr,de)=if multilingual and meta.lang_code=="fr"{fr}else if multilingual and meta.lang_code=="de"{de}else{en}
  let size=if large{10.46pt}else{9.96pt}
  let baseline=if large{13.95pt}else{12.95pt}
  let small=if large{9.36pt}else{8.97pt}
  let headsize=if large{8.37pt}else{8.37pt}
  let title-size=if large{13.15pt}else{14.35pt}
  let short=if has(g("running_title")){g("running_title")}else{meta.title}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:170mm,height:240mm,margin:(inside:20mm,outside:25mm,top:23mm,bottom:26mm),header-ascent:33%,header:context{
    let p=here().page()
    set text(size:headsize)
    if p==1{
      [#journal (submitted)]
    }else{
      let odd=calc.odd(p)
      grid(columns:(1fr,1fr),align:(left,right),if odd{short}else{str(p)},if odd{str(p)}else{shortnames})
    }
  })
  set text(font:if next or g("journal_layout",d:"emss")=="zaa"{latin-serif}else{("TeX Gyre Termes",)+latin-serif},size:size,lang:if multilingual{meta.lang_code}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1.5em,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:baseline*2,below:baseline,sticky:true)
  show heading.where(level:1):set text(size:(if large{11.76pt}else{11.96pt}))
  show heading.where(level:2):set block(above:baseline*1.5,below:baseline/2)
  
  show heading.where(level:3):set block(above:baseline/2,below:0pt)
  show heading.where(level:4):set block(above:baseline/2,below:0pt)
  set enum(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:small)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:headsize)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let details()=if named{
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
      block(width:100%,above:5pt,below:3pt,{
        set text(size:small)
        set par(first-line-indent:0pt,justify:false,leading:2.5pt,spacing:2.5pt)
        strong(a.name)
        let marked=authors.filter(x=>x.at("corresponding",default:false))
        let fallback=authors.find(x=>has(x.at("email",default:"")))
        if a.at("corresponding",default:false) or (next and marked.len()==0 and a==fallback){[ (corresponding author)]}
        parbreak()
        if units.len()>0{units.join("; ");parbreak()}
        for k in (if next{("department","location","city","country","address","present_address","email","orcid","note")}else{("address","present_address","email","orcid","note")}){if has(a.at(k,default:"")){if k=="present_address"{[Present address: ]};a.at(k);parbreak()}}
      })
    }
    if has(s("author-details")){s("author-details");parbreak()}
    if has(s("appendix-authors")){s("appendix-authors");parbreak()}
  }
  let section(label,v)=if has(v){block(width:100%,above:baseline,below:baseline/2,[#strong(label) #v]);parbreak()}
  let msc()={
    if has(g("msc_primary")) or has(g("msc_secondary")){[ #emph[Mathematics Subject Classification 2020:] #g("msc_primary")#if has(g("msc_primary")){[ (primary)]}#if has(g("msc_secondary")){[; #g("msc_secondary") (secondary)]}.];parbreak()}
  }
  let keys()=if meta.keywords_list.len()>0{[#emph[Keywords:] #meta.keywords_list.join(", ").];parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:small,leading:2.5pt,entry-spacing:2.5pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:"theorem"):set figure(numbering:num)
    show figure.where(kind:"lemma"):set figure(numbering:num)
    show figure.where(kind:"proposition"):set figure(numbering:num)
    show figure.where(kind:"corollary"):set figure(numbering:num)
    show figure.where(kind:"definition"):set figure(numbering:num)
    show figure.where(kind:"algorithm"):set figure(numbering:num)
    set figure(numbering:num) if appendix
    oni-run-in-headings(run.join(),levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        counter(math.equation).update(0)
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let cover=s(if named{"cover-letter"}else{"cover-letter-blind"})
  let supplement()={heading(numbering:none)[Supplementary material];s("supplementary")}
  if mode=="cover-letter"{
    set page(paper:"a4",margin:25mm,header:none)
    set text(size:12pt)
    block(width:100%,below:10pt,strong[Cover letter])
    block(width:100%,below:8pt,strong(meta.title))
    if named{authors.map(a=>a.name).join(", ");parbreak()}
    cover
  }else if mode=="supplement"{supplement();bib()}
  else{
    v(40pt)
    let authors-line=if named{authors.map(a=>a.name).join(", ",last:", and ")}else{[]}
    
    align(if g("journal_layout",d:"emss")=="cmh"{left}else{center},{
      set par(justify:false,first-line-indent:0pt)
      block(width:100%,below:13pt,sticky:true,text(size:title-size,weight:"bold",meta.title))
      if has(authors-line){block(width:100%,below:12pt,text(size:if large{11.76pt}else{11.96pt},authors-line))}
    })
    if has(g("msc_primary")) or has(g("msc_secondary")) or meta.keywords_list.len()>0{
      footnote(numbering:n=>[],{msc();keys()})
      counter(footnote).update(0)
    }
    if has(s("abstract")){block(width:100%,above:8pt,below:12pt,text(size:small,[#strong[Abstract.] #s("abstract")]))}
    if has(s("abstract-translated")){block(width:100%,text(size:small,s("abstract-translated")))}
    
    if has(s("body")){body(s("body"))}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{block(width:100%,above:baseline,below:baseline/2,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
      let ap=s("appendix")
      body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
    }
    if named{section([Acknowledgements.],s("acknowledgements"))}
    section([Funding.],s(if named{"funding"}else{"funding-blind"}))
    section([AI disclosure.],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
    if has(s("supplementary")) and mode=="main"{msg([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.],[Das Zusatzmaterial wird separat eingereicht.]);parbreak()}
    if has(cover) and mode=="main"{msg([The cover letter is supplied separately.],[La lettre de soumission est fournie séparément.],[Das Anschreiben wird separat eingereicht.]);parbreak()}
    bib()
    details()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}
      if has(cover){pagebreak(weak:true);heading(numbering:none)[Cover letter];cover}
    }
  }
}
