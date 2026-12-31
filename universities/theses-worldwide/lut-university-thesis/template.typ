#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"")
  let fi=meta.at("lang_code",default:"en")=="fi" or val("thesis_language")=="fi"
  let tr(a,b)=if fi {a}else{b}
  let degree(f)=if val("degree")=="bachelor" {if f{[Kandidaatintyö]}else{[Bachelor's thesis]}}else if f{if val("degree")=="master-progradu"{[Pro gradu -tutkielma]}else{[Diplomityö]}}else{[Master's thesis]}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(x=>x!="")}else{()}
  let title=meta.title
  let sans=val("font_choice")=="sans"
  let fonts=if sans{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let size=if sans{11pt}else{12pt}
  let lead=if sans{8pt}else{8.7pt}
  let university(f)=if f{[Lappeenrannan–Lahden teknillinen yliopisto LUT]}else{[Lappeenranta–Lahti University of Technology LUT]}
  let chap=tr([Luku],[Chapter])
  let app=tr([Liite],[Appendix])
  let work=("abstract","abstract-en","abstract-fi","acknowledgements","abbreviations","ai-disclosure","body","bibliography","appendix").any(has)
  let declared=val("turnitin")=="confirmed" or val("ai_used") in ("no","yes") or val("responsibility")=="confirmed" or has("ai-disclosure")
  let main-end=<lut-main-end>
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title in (none,[],""){degree(fi)}else{title},author:names)
  set page(paper:"a4",margin:(top:35mm,left:35mm,right:20mm,bottom:20mm),numbering:none)
  set text(font:fonts,size:size,lang:tr("fi","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+8pt,justify:true,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set par(justify:false,leading:lead,spacing:lead+8pt)
    if named and has("cover-logo") {
      place(top+left,block(width:38mm,{
        show figure:set figure(numbering:none,outlined:false)
        show figure.caption:_=>none
        s("cover-logo")
      }))
    } else {place(top+left,text(size:16pt,weight:"bold",[LUT University]))}
    v(76mm)
    if title not in (none,[],""){block(text(weight:"bold",upper(title)))}
    if filled("subtitle"){block(val("subtitle"))}
    v(1fr)
    block(university(fi))
    block([#if filled("programme"){val("programme");[, ]}#degree(fi)])
    if filled("title_subprogram"){block(val("title_subprogram"))}
    if filled("year"){block(str(val("year")))}
    if names.len()>0{block(names.join(", "))}
    if named and filled("examiner"){block([#tr([Tarkastaja(t):],[Examiner(s):]) #val("examiner")])}
    if named and filled("examiner2"){block(inset:(left:22mm),val("examiner2"))}
  }
  if work {
    set heading(numbering:none)
    show heading:set text(weight:"regular",size:size)
    show heading:set block(above:0pt,below:16pt,sticky:true)
    let abstract-page(k,f,translated:false)=if has(k){
      pagebreak(weak:true)
      let loc(a,b)=if f{a}else{b}
      heading(outlined:false,loc([TIIVISTELMÄ],[ABSTRACT]))
      set text(lang:loc("fi","en"))
      set par(leading:if sans{3.7pt}else{1.8pt},spacing:4pt,justify:false)
      block(university(f))
      if filled("faculty"){block(val("faculty"))}
      if filled("programme"){block(val("programme"))}
      if filled("partner"){block([#loc([Yhteistyöyliopisto:],[In co-operation with:]) #val("partner")])}
      if names.len()>0{block(above:20pt,names.join(", "))}
      if title not in (none,[],"") or (translated and filled("other_title")){block(above:20pt,strong(if translated and filled("other_title"){val("other_title")}else{title}))}
      block(above:20pt,degree(f))
      if filled("year"){block(str(val("year")))}
      context {
        let pg=counter(page).at(query(main-end).first().location()).first()
        let figs=query(figure.where(kind:image,outlined:true)).len()
        let tabs=query(figure.where(kind:table,outlined:true)).len()
        let apps=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>query(main-end).first().location().page()).len()
        block(if f{[#pg sivua, #figs kuvaa, #tabs taulukkoa ja #apps liitettä]}else{[#pg pages, #figs figures, #tabs tables and #apps appendices]})
      }
      if named and filled("examiner"){block([#loc([Tarkastaja(t):],[Examiner(s):]) #val("examiner") #if filled("examiner2"){[, #val("examiner2")] }])}
      if meta.keywords_list.len()>0{block([#loc([Avainsanat:],[Keywords:]) #meta.keywords_list.join(", ")])}
      {
        set par(justify:true,spacing:8pt)
        block(above:20pt,s(k))
      }
    }
    abstract-page(if not has("abstract") and has(if fi{"abstract-fi"}else{"abstract-en"}){if fi{"abstract-fi"}else{"abstract-en"}}else{"abstract"},fi)
    if fi{abstract-page("abstract-en",false,translated:true)}else{abstract-page("abstract-fi",true,translated:true)}
    if named and has("acknowledgements"){pagebreak(weak:true);heading(outlined:false,tr([KIITOKSET],[ACKNOWLEDGEMENTS]));s("acknowledgements")}
    if has("abbreviations"){pagebreak(weak:true);heading(outlined:false,tr([SYMBOLI- JA LYHENNELUETTELO],[SYMBOLS AND ABBREVIATIONS]));s("abbreviations")}
    if declared{
      pagebreak(weak:true)
      heading(outlined:false,tr([ILMOITUKSET],[DECLARATIONS]))
      if val("turnitin")=="confirmed"{strong([Turnitin]);parbreak();tr([Tämän opinnäytetyön alkuperäisyys on tarkistettu Turnitin-samankaltaisuuden tarkastuspalvelun avulla.],[The originality of this thesis has been reviewed with the Turnitin similarity checking service.])}
      if val("ai_used") in ("yes","no") or has("ai-disclosure"){
        parbreak();strong(tr([Tekoäly],[AI usage]));parbreak()
        if val("ai_used")=="no"{tr([Tämän opinnäytetyön kirjoittaja ei ole käyttänyt tekoälytyökaluja opinnäytetyön tekemisessä.],[The author of this thesis did not use any AI tools during the preparation of the thesis.])}
        if val("ai_used")=="yes"{tr([Tämän opinnäytetyön kirjoittaja on käyttänyt seuraavia tekoälytyökaluja opinnäytetyön tekemisessä:],[The author used the following AI tools during preparation of the thesis:])}
        if has("ai-disclosure"){parbreak();s("ai-disclosure")}
      }
      if val("responsibility")=="confirmed"{parbreak();strong(tr([Vastuu],[Responsibility]));parbreak();tr([Kirjoittaja ottaa täyden vastuun tämän opinnäytetyön sisällöstä ja on tarkistanut ja muokannut mahdollisen tekoälyn avulla tuotetun sisällön.],[The author takes full responsibility for the content of this thesis and has reviewed and edited the content generated by the possible use of AI tools.])}
    }
    pagebreak(weak:true)
    set page(numbering:"1",header:context align(right,counter(page).display("1")),header-ascent:18.6mm,footer:none)
    context if query(heading.where(supplement:chap,outlined:true)).len()>0{
      heading(outlined:false,strong(tr([Sisällysluettelo],[Table of contents])))
      if has("abstract"){block(tr([Tiivistelmä],[Abstract]))}
      if fi and has("abstract-en"){block([Abstract])} else if not fi and not has("abstract") and has("abstract-en"){block([Abstract])}
      if not fi and has("abstract-fi"){block([Tiivistelmä])} else if fi and not has("abstract") and has("abstract-fi"){block([Tiivistelmä])}
      if named and has("acknowledgements"){block(tr([Kiitokset],[Acknowledgements]))}
      if has("abbreviations"){block(tr([Symboli- ja lyhenneluettelo],[Symbols and abbreviations]))}
      if declared{block(tr([Ilmoitukset],[Declarations]))}
      v(12pt)
      {
        set par(leading:lead,spacing:lead)
        outline(title:none,target:heading.where(supplement:chap),depth:3,indent:12pt)
      }
      if has("appendix"){
        block(above:24pt,tr([Liitteet],[Appendices]))
        context for h in query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>query(main-end).first().location().page()){
          block(link(h.location(),[#app #counter(heading).at(h.location()).first(). #h.body]))
        }
      }
      pagebreak(weak:true)
    }
    if val("lists") in ("figures","both"){
      heading(outlined:false,tr([Kuvaluettelo],[Figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
    }
    if val("lists")=="both"{
      heading(outlined:false,tr([Taulukkoluettelo],[Tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
    }
    pagebreak(weak:true)
    set heading(numbering:"1.1",supplement:chap)
    show heading.where(level:1):set text(size:16pt,weight:"regular")
    show heading.where(level:1):set block(above:0pt,below:tr(57pt,48pt),sticky:true)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    show heading.where(level:2):set text(size:tr(12pt,13pt),weight:"regular")
    show heading.where(level:2):set block(above:32pt,below:32pt,sticky:true)
    show heading.where(level:3):set text(size:12pt,weight:"regular")
    show heading.where(level:3):set block(above:32pt,below:32pt,sticky:true)
    show heading.where(level:2):set block(inset:(left:tr(0pt,18pt)))
    show heading.where(level:3):set block(inset:(left:tr(18pt,36pt)))
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:4):set text(weight:"bold",size:size)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:lead+8pt,below:lead)
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none,outlined:false)
    set figure(numbering:"1",gap:8pt)
    show figure:set block(above:lead+size,below:lead+size)
    show figure.caption:set text(size:12pt,weight:"regular")
    show figure.caption:set par(leading:2pt,spacing:2pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set figure.caption(separator:[. ])
    show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,context [#if c.numbering!=none{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())).]} #c.body]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:2pt,spacing:2pt,justify:false)
    show quote.where(block:true):set par(leading:2pt,spacing:8pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body"){s("body")}
    if has("bibliography"){
      heading(level:1,numbering:none,supplement:chap,tr([Lähteet],[References]))
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead+8pt,hanging-indent:0pt)
    }
    [#metadata(none)<lut-main-end>]
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:app)
      show heading.where(level:1):set heading(numbering:n=>[#app #n.],supplement:none)
      show heading.where(level:1):set text(size:size,weight:"regular")
      show heading.where(level:1):set block(above:0pt,below:24pt)
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      set page(numbering:none,header-ascent:18.6mm,header:context{
        let starts=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>query(main-end).first().location().page()).map(h=>h.location().page())
        let now=here().page()
        let prev=starts.filter(x=>x<=now)
        let following=starts.filter(x=>x>now)
        if prev.len()>0{
          let first=prev.last()
          let last=if following.len()>0{following.first()-1}else{query(<lut-final-end>).first().location().page()}
          if last>first{align(right,str(now - first + 1))}
        }
      },footer:none)
      s("appendix")
      [#metadata(none)<lut-final-end>]
    }
  }
}
