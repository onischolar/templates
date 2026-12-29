#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let fr=meta.lang_code=="fr"
  let t(en,fr-text)=if fr{fr-text}else{en}
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","tail-tables","title","review-copy","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)

  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,t([References],[Références]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([#t("Present address","Adresse actuelle"): #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[#t(" (Corresponding author)"," (Auteur correspondant)")]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      }
    }
    section(t("Contact details","Coordonnées"),"contact-details")
    section(t("Present address","Adresse actuelle"),"present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([#strong(t("Keywords:","Mots-clés :")) #meta.keywords_list.join("; ")])}
  let abstract()={
    section(t("Abstract","Résumé"),"abstract")
    keywords()
  }
  let declarations()={
    section(t("Funding","Financement"),"funding")
    section(t("Authors’ contributions","Contributions des auteurs"),"author-contributions")
    section(t("Declaration of interest","Déclaration de conflits d’intérêts"),"conflicts")
    if not present("conflicts") and g("conflict_status")=="none"{heading(numbering:none,t([Declaration of interest],[Déclaration de conflits d’intérêts]));t([The authors declare no competing interests.],[Les auteurs déclarent n’avoir aucun conflit d’intérêts.])}
    section(t("Data availability statement","Déclaration de disponibilité des données"),"data-availability")
    section(t("Ethical statement","Déclaration éthique"),"ethics")
    if not present("ethics") and g("ethics_status")=="not-applicable"{heading(numbering:none,t([Ethical statement],[Déclaration éthique]));t([Not applicable.],[Sans objet.])}
    section(t("Acknowledgments","Remerciements"),"acknowledgements")
  }
  let disclosure()={
    let keys=if named{("ai-declaration","ai-declaration-blind")}else{("ai-declaration-blind",)}
    let vals=keys.map(s).filter(has)
    if vals.len()>0{heading(numbering:none,t([Declaration of AI use],[Déclaration d’utilisation de l’intelligence artificielle]));for v in vals{v;parbreak()}}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:t([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([#t([Appendix],[Annexe]) #letter#if h.body not in ([Appendix],[Annexe]){[. #h.body]}]))
        if cuts.len()==0{heading(level:1,t([Appendix],[Annexe]))}
        pieces.slice(start,end).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — the table follows References.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — artwork is submitted separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — the table follows References.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none,t([Figure legends],[Légendes des figures]))}
    for (i,r) in rows.enumerate(){
      if (kind==table and ((i==0 and mode!="tables") or (i>0 and mode=="tables"))) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={s("body");s("figures");s("tables");appendix()}
  if mode=="title"{title();if named{identity();declarations();disclosure()}}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{t([Separate tables],[Tableaux séparés])}else{t([Separate artwork],[Figures séparées])})}
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section(t("Figure legends","Légendes des figures"),"figure-legends")}
  }
  else if mode=="supplement"{title(t:t([Supporting information],[Informations complémentaires]));s("supplement");refs()}
  else{
    title()
    if named{identity()}
    abstract()
    main-text()
    if named{declarations()}
    else{
      section(t("Declaration of interest","Déclaration de conflits d’intérêts"),"conflicts-blind")
      if not present("conflicts-blind") and g("conflict_status")=="none"{heading(numbering:none,t([Declaration of interest],[Déclaration de conflits d’intérêts]));t([The authors declare no competing interests.],[Les auteurs déclarent n’avoir aucun conflit d’intérêts.])}
      section(t("Data availability statement","Déclaration de disponibilité des données"),"data-availability-blind")
      section(t("Ethical statement","Déclaration éthique"),"ethics-blind")
      if not present("ethics-blind") and g("ethics_status")=="not-applicable"{heading(numbering:none,t([Ethical statement],[Déclaration éthique]));t([Not applicable.],[Sans objet.])}
    }
    disclosure()
    refs()
    section(t("Figure legends","Légendes des figures"),"figure-legends")
    if present("supplement"){
      if mode=="review-copy"{section(t("Supporting information","Informations complémentaires"),"supplement")}
      else{block(text(style:"italic",t("Supporting information is submitted separately.","Les informations complémentaires sont remises séparément.")))}
    }
  }
}
