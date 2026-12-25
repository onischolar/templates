#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"",[])
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(n,e)=if nl {n} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set text(font:("Calibri",)+latin-sans,size:10.5pt,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3pt,spacing:5pt)
  set document(title:if meta.title in (none,[], "") {tr([Proefschrift],[Doctoral dissertation])} else {meta.title},author:names)
  set page(width:180mm,height:260mm,binding:left,margin:(inside:26mm,outside:18mm,top:25mm,bottom:35mm),numbering:none)
  let logo(k)={
    show figure:set figure(numbering:none,outlined:false)
    show figure.caption:_=>none
    show image:set image(width:50mm,height:17mm,fit:"contain")
    part(k)
  }
  {
    set par(justify:false,spacing:4pt)
    grid(columns:(1fr,1fr),gutter:8mm,
      align(left,{if has("cover-logo") {logo("cover-logo")};if filled("faculty"){block(val("faculty"))};if filled("department"){block(val("department"))}}),
      align(right,{if has("partner-logo"){logo("partner-logo")};if filled("partner"){block(val("partner"))};if filled("partner_degree"){block(val("partner_degree"))}}))
    v(1fr)
    align(center,{
      if named and val("embargo") in ("limited","full") {block(text(weight:"bold",tr([Vertrouwelijk],[Confidential])))}
      block(text(size:20pt,weight:"bold",meta.title))
      if filled("degree") {
        v(22pt)
        block(tr([Proefschrift voorgelegd tot het behalen van de graad van #val("degree") aan de Universiteit Antwerpen],[Thesis submitted for the degree of #val("degree") at the University of Antwerp]))
        if filled("partner") {block([#tr([en],[and]) #val("partner")])}
        if names.len()>0 {block(tr([te verdedigen door],[to be defended by]))}
      }
      if names.len()>0 {v(12pt);block(text(size:14pt,weight:"bold",names.join(", ")))}
    })
    v(1fr)
    grid(columns:(1fr,auto),gutter:8mm,align(left,{
      if named and filled("advisor") {block([#tr([Promotor(en)],[Supervisor(s)]): #val("advisor")])}
    }),align(right,{if filled("date"){[#tr([Antwerpen],[Antwerp]), #val("date")]}}))
  }
  if val("edition")!="cover" {
    let declaration=named and (val("integrity")=="confirmed" or val("embargo") in ("limited","full") or has("colophon"))
    if declaration {
      pagebreak(weak:true)
      if has("colophon"){part("colophon");v(12pt)}
      if val("integrity")=="confirmed" {
        [The PhD researcher and supervisor(s) declare that the PhD research was conducted according to the principles of scientific integrity, as mentioned in the general PhD regulations and charter for PhD researchers of UAntwerp and the integrity charter for PhD researchers and supervisors affiliated with the University of Antwerp.]
      }
      if val("embargo")=="limited" and filled("embargo_start") and filled("embargo_end") {
        block([The author of this thesis declares that this document is marked confidential from #val("embargo_start") until #val("embargo_end") (embargo period), and becomes freely accessible after this embargo period. During the embargo period the content of this doctoral thesis is confidential and is reserved solely for use by the supervisors and the doctoral jury to evaluate the doctoral quality of the thesis. Any distribution, copying or dissemination of this document in whole or in part shall comply with all applicable legal stipulations governing the use of confidential information. The use of the information contained herein by any other person or entity is prohibited.])
      }
      if val("embargo")=="full" {
        block([The author of this thesis declares that this document is marked confidential. The content of this doctoral thesis is confidential and is reserved solely for use by the supervisors and the doctoral jury to evaluate the doctoral quality of the thesis. Any distribution, copying or dissemination of this document in whole or in part shall comply with all applicable legal stipulations governing the use of confidential information. The use of the information contained herein by any other person or entity is prohibited.])
      }
    }
    if not nl and filled("title_nl") {
      pagebreak(weak:true)
      set par(justify:false)
      align(center,{
        v(45mm)
        block(text(size:20pt,weight:"bold",val("title_nl")))
        if filled("degree_nl") {v(18pt);block([Proefschrift ingediend tot het behalen van de graad van #val("degree_nl") aan de Universiteit Antwerpen])}
        if names.len()>0 {block([te verdedigen door]);block(text(weight:"bold",names.join(", ")))}
      })
    }
    if ("abstract","abstract-other","abbreviations","acknowledgements","body","bibliography","appendix").any(has) {
      pagebreak(weak:true)
      set page(numbering:"1",footer:context align(center,counter(page).display()))
      set heading(numbering:none,supplement:tr([Hoofdstuk],[Chapter]))
      show heading:set text(weight:"bold")
      show heading:set par(justify:false)
      show heading:set block(above:5pt,below:5pt)
      show heading.where(level:1):set text(size:20pt)
      show heading.where(level:2):set text(size:14pt)
      show heading.where(level:3):set text(size:12pt)
      context if query(heading).filter(h=>h.outlined).len()>0 {outline(title:tr([Inhoudsopgave],[Table of contents]),depth:3)}
      let section(k,title)=if has(k) {
        pagebreak(weak:true)
        heading(level:1,title)
        part(k)
      }
      section("abstract",tr([Samenvatting],[Summary]))
      section("abstract-other",tr([Summary],[Nederlandstalige samenvatting]))
      section("abbreviations",tr([Lijst van afkortingen],[List of abbreviations]))
      if named {section("acknowledgements",tr([Dankwoord],[Acknowledgements]))}
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"1.1")
      show heading.where(level:1):h=>{
        if h.numbering!=none {
          pagebreak(weak:true)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        h
      }
      set figure(numbering:n=>[#counter(heading).get().first().#n],gap:4pt)
      show figure.where(kind:table):set figure.caption(position:bottom)
      show figure.caption:set text(size:9pt)
      show figure.caption:set par(justify:false,leading:3pt)
      show figure.caption:set block(width:100%,sticky:true)
      show figure.caption:set align(left)
      set table(inset:3pt,align:left+top)
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
      if has("body"){part("body")}
      set heading(numbering:none)
      if has("bibliography"){
        pagebreak(weak:true)
        heading(level:1,tr([Literatuurlijst],[References]))
        render-bib(part("bibliography"),size:10.5pt,leading:3pt,entry-spacing:5pt,hanging-indent:12pt)
      }
      if has("appendix") {
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        part("appendix")
      }
      context if query(figure.where(kind:image)).filter(x=>x.numbering!=none).len()>0 {
        pagebreak(weak:true)
        set heading(numbering:none)
        heading(level:1,tr([Lijst van figuren],[List of figures]))
        outline(title:none,target:figure.where(kind:image))
      }
      context if query(figure.where(kind:table)).len()>0 {
        pagebreak(weak:true)
        set heading(numbering:none)
        heading(level:1,tr([Lijst van tabellen],[List of tables]))
        outline(title:none,target:figure.where(kind:table))
      }
    }
  }
}
