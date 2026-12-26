#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("document_language",default:"fr")!="en" { "abstract-fr" } else { "abstract-en" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"",[])
  let doctoral=val("degree") in ("doctoral","cotutelle")
  let joint=val("degree")=="cotutelle"
  let fr=val("document_language")!="en"
  let tr(a,b)=if fr{a}else{b}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(x=>x not in (none,""))}else{()}
  let title=meta.title
  let title-ok=title not in (none,[], "")
  let art(k)={show figure:set figure(numbering:none,outlined:false);show figure.caption:_=>none;s(k)}
  let univ=[Université Paris Nanterre]
  let red=rgb("b90930")
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title-ok{title}else{tr([Mémoire],[Thesis])},author:names)
  set page(paper:"a4",margin:(x:42pt,y:35pt),numbering:none)
  set text(font:if doctoral{latin-serif}else{latin-sans},size:12pt,lang:"fr",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,justify:false)
  {
    if doctoral{
      grid(columns:(1fr,1fr),gutter:15pt,align:(left+top,right+top),
        block(width:180pt,if named and has("cover-logo"){art("cover-logo")}else{
          block(fill:red,inset:12pt,text(fill:white,weight:"bold",size:15pt,univ))
        }),
        if joint{
          block(width:160pt,if named and has("partner-logo"){art("partner-logo")}else if filled("partner"){val("partner")})
        }else{
          text(size:11pt,weight:"bold",align(right,[#if filled("school"){val("school")}#if filled("laboratory"){linebreak();val("laboratory")}]))
        }
      )
      if joint{block(above:12pt,text(size:11pt,weight:"bold",[#if filled("school"){val("school")}#if filled("laboratory"){linebreak();val("laboratory")}]))}
      align(center,{
        v(32pt)
        if names.len()>0{block(text(size:25pt,names.join(", ")))}
        v(15pt)
        if title-ok or filled("subtitle"){
          block(width:100%,stroke:.5pt+red,inset:12pt,{
            if title-ok{text(fill:red,weight:"bold",size:25pt,title)}
            if filled("subtitle"){parbreak();text(fill:red,style:"italic",size:16pt,val("subtitle"))}
          })
        }
        v(25pt)
        if filled("date"){[Thèse présentée et soutenue publiquement le #val("date")];parbreak()}
        if filled("diploma"){[en vue de l’obtention du #val("diploma")];parbreak()}
        if filled("programme"){val("programme");parbreak()}
        [de l’Université Paris Nanterre]
        if joint and filled("partner"){linebreak();[et de #val("partner")]}
        if named and filled("supervisor"){parbreak();[sous la direction de #val("supervisor")]}
        if named and filled("cosupervisor"){parbreak();[et de #val("cosupervisor")]}
        if named and filled("jury"){
          v(18pt)
          strong[Jury :]
          v(6pt)
          let rows=val("jury").split("\n").map(r=>r.split("|")).filter(r=>r.len()==3)
          if rows.len()>0{
            table(columns:(.8fr,1fr,1.5fr),inset:8pt,stroke:.4pt+gray,align:(center+horizon,center+horizon,left+top),..rows.flatten())
          }
        }
      })
    }else{
      align(center,{
        block(width:230pt,if named and has("cover-logo"){art("cover-logo")}else{text(size:22pt,weight:"bold",univ)})
        if filled("school"){text(size:13pt,val("school"))}
        v(1fr)
        if names.len()>0{block(text(size:22pt,names.join(", ")))}
        v(1fr)
        if title-ok or filled("subtitle"){
          block(width:100%,stroke:.6pt,inset:12pt,{
            if title-ok{text(size:24pt,title)}
            if filled("subtitle"){parbreak();text(size:18pt,val("subtitle"))}
          })
        }
        v(1fr)
        if filled("date"){[Mémoire soutenu le #val("date").];parbreak()}
        if filled("diploma"){[en vue de l’obtention du #val("diploma")];parbreak()}
        if filled("programme"){val("programme");parbreak()}
        [de l’Université Paris Nanterre]
        if named and filled("supervisor"){v(22pt);[sous la direction de #val("supervisor")]}
        v(1fr)
      })
    }
  }
  if ("abstract","abstract-fr","abstract-en","summary-fr","dedication","acknowledgements","body","bibliography","appendix").any(has) or ("title_fr","title_en","keywords_fr","keywords_en").any(filled){
    set page(margin:25mm,numbering:"1",number-align:center+bottom)
    pagebreak(weak:true)
    set text(font:if val("running_font")=="serif"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans},size:12pt,lang:tr("fr","en"))
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:18pt,all:true),justify:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:14pt,below:6pt,sticky:true)
    let prelim(k,title)=if has(k){heading(level:1,numbering:none,outlined:false,title);s(k)}
    let french=has("abstract-fr") or (fr and has("abstract")) or filled("title_fr") or filled("keywords_fr")
    let english=has("abstract-en") or (not fr and has("abstract")) or filled("title_en") or filled("keywords_en")
    if french or english{
      if french{
        if filled("title_fr"){text(weight:"bold",val("title_fr"));parbreak()}
        heading(level:1,numbering:none,outlined:false,[Résumé])
        if fr and has("abstract"){s("abstract")}
        if has("abstract-fr"){if fr and has("abstract"){parbreak()};s("abstract-fr")}
        if filled("keywords_fr"){parbreak();[#strong[Mots-clés :] #val("keywords_fr")]}
      }
      if english{
        if filled("title_en"){parbreak();text(weight:"bold",val("title_en"))}
        heading(level:1,numbering:none,outlined:false,[Abstract])
        if not fr and has("abstract"){s("abstract")}
        if has("abstract-en"){if not fr and has("abstract"){parbreak()};s("abstract-en")}
        if filled("keywords_en"){parbreak();[#strong[Keywords:] #val("keywords_en")]}
      }
      if doctoral and filled("laboratory"){parbreak();val("laboratory")}
      pagebreak(weak:true)
    }
    if has("summary-fr"){prelim("summary-fr",[Résumé substantiel en français]);pagebreak(weak:true)}
    if named and has("dedication"){s("dedication");pagebreak(weak:true)}
    if named and has("acknowledgements"){prelim("acknowledgements",tr([Remerciements],[Acknowledgements]));pagebreak(weak:true)}
    let listing(title,depth)={
      heading(level:1,numbering:none,outlined:false,title)
      set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
      outline(title:none,depth:depth)
    }
    context if query(heading.where(outlined:true)).len()>0{
      listing(tr([Sommaire],[Contents]),1)
      pagebreak(weak:true)
    }
    set heading(numbering:"1.1",supplement:tr([Chapitre],[Chapter]))
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:2):set text(size:13pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    show figure.where(kind:table):set figure(supplement:tr([Tableau],[Table]),gap:5pt)
    show figure.where(kind:image):set figure(supplement:[Figure],gap:5pt)
    show table.cell:set align(left+top)
    show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    set math.equation(numbering:"(1)")
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Bibliographie],[References]))
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:12pt,hanging-indent:18pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Annexe],[Appendix]))
      s("appendix")
    }
    context if query(heading.where(outlined:true)).len()>0{
      pagebreak(weak:true)
      listing(tr([Table des matières],[Table of Contents]),4)
      if query(figure.where(kind:image,outlined:true)).len()>0{
        heading(level:1,numbering:none,outlined:false,tr([Table des figures],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
      }
      if query(figure.where(kind:table,outlined:true)).len()>0{
        heading(level:1,numbering:none,outlined:false,tr([Table des tableaux],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
    }
  }
}
