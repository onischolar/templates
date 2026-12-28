#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let fi=get("language")=="fi" or meta.at("lang",default:"").starts-with("fi")
  let la=if fi{"fi"}else{"en"}
  let tr(f,e)=if fi{f}else{e}
  let named=not meta.is_blind
  let people=if named{meta.authors.sorted(key:a=>lower(a.at("surname",default:a.at("family_name",default:a.name.split(" ").last()))))}else{()}
  let names=people.map(a=>a.name)
  let author=names.join(", ",last:tr(" ja "," and "))
  let master=get("document_kind")=="master"
  let kind=if master{tr("Opinnäytetyö, ylempi AMK","Master’s thesis")}else{tr("Opinnäytetyö, AMK","Bachelor’s thesis")}
  let ai-required=named and (has(at("ai-declaration")) or get("ai_use") in ("yes","no") or (has(at("body")) and names.len()>0))
  let work=("ai-declaration","abstract","abstract-en","preface","acknowledgements","body","bibliography","bib_manual","appendix","abbreviations").any(k=>has(at(k)))
  set document(title:meta.title,author:names)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  set text(font:("Arial",)+latin-sans,size:12pt,lang:la,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(leading:4.56pt,spacing:16.56pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:1):set block(width:100%,above:60pt,below:36pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:30pt,below:18pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:30pt,below:18pt,sticky:true)
  show heading.where(level:4):set block(width:100%,above:30pt,below:18pt,sticky:true)
  show heading.where(level:5):set block(width:100%,above:30pt,below:18pt,sticky:true)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:10mm))
  show raw:set text(font:("Courier New",)+mono-stack,size:12pt)
  show raw.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
  set figure(numbering:"1",gap:5.5pt)
  show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,{
      set text(size:12pt,weight:"regular")
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      align(left,[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering):]} #it.body])
    })
  }else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,stroke:.5pt)
  show table:set par(first-line-indent:0pt,leading:1.8pt,spacing:2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  let center-line(b,size:14pt,weight:"regular")=align(center,block(width:100%,text(size:size,weight:weight,hyphenate:false,b)))
  set page(paper:"a4",margin:(top:140mm,bottom:20mm,left:20mm,right:20mm),numbering:none,background:image("samk-cover.jpg",width:210mm,height:297mm,fit:"stretch",alt:"SAMK logo and blue cover decoration"))
  {
    set par(leading:2.1pt,spacing:2.1pt)
    if has(author){center-line(author);v(42pt)}
    center-line(meta.title,size:24pt,weight:"bold")
    if has(get("subtitle")){v(12pt);center-line(get("subtitle"),size:18pt)}
    v(1fr)
    if has(get("degree")){center-line(get("degree"))}
    if has(get("year")){center-line(get("year"))}
    v(16pt)
    center-line([Satakunnan ammattikorkeakoulu | Satakunta University of Applied Sciences])
    v(12pt)
  }
  if work{
    next()
    set page(margin:20mm,background:none,numbering:none)
    let front(t,b)={
      next()
      show heading:set block(width:100%,above:0pt,below:36pt,sticky:true)
      heading(level:1,numbering:none,outlined:false,t)
      b
    }
    let abstractpage(isfi,b)=front(if isfi{[Tiivistelmä]}else{[Abstract]},{
      set text(lang:if isfi{"fi"}else{"en"})
      set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt,justify:true)
      let ar(f,e)=if isfi{f}else{e}
      let other=fi and not isfi
      let t=if other and has(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
      let sub=if other{get("subtitle_en")}else{get("subtitle")}
      let deg=if other{get("degree_en")}else{get("degree")}
      let dt=if other and has(get("date_en")){get("date_en")}else{get("date")}
      if has(author){[#strong(ar([Tekijä(t)],[Author(s)])): #names.join(", ",last:ar(" ja "," and "))];parbreak()}
      [#strong(ar([Työn nimi],[Thesis title])): #t#if has(sub){[: #sub]}]
      parbreak()
      [#strong(ar([Työn tyyppi],[Thesis type])): #if master{ar([Opinnäytetyö, ylempi AMK],[Master’s thesis])}else{ar([Opinnäytetyö, AMK],[Bachelor’s thesis])}]
      if has(deg){parbreak();[#strong(ar([Tutkinto-ohjelma],[Degree programme])): #deg]}
      if has(dt){parbreak();[#strong(ar([Julkaisuaika],[Publication date])): #dt]}
      parbreak()
      [#strong(ar([Sivumäärä],[Number of pages])): #context counter(page).final().first()]
      v(24pt)
      b
      let kws=if other{meta.at("keywords_en_list",default:())}else{meta.keywords_list}
      if kws.len()>0{parbreak();[#ar([Asiasanat],[Keywords]): #kws.join(", ")]}
      if has(get("cc_licence")){parbreak();get("cc_licence")}
    })
    if has(at("abstract")){
      abstractpage(fi,{
        at("abstract")
        if not fi and has(at("abstract-en")){parbreak();at("abstract-en")}
      })
    }
    if has(at("abstract-en")) and fi{abstractpage(false,at("abstract-en"))}
    if not fi and has(at("abstract-en")) and not has(at("abstract")){abstractpage(false,at("abstract-en"))}
    if named and (has(at("preface")) or has(at("acknowledgements"))){
      front(tr([Alkusanat],[Preface]),{
        if has(at("preface")){at("preface")}
        if has(at("acknowledgements")){if has(at("preface")){parbreak()};at("acknowledgements")}
      })
    }
    let ap=tr([Liite],[Appendix])
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")) or ai-required{
      front(tr([Sisällys],[Contents]),{
        set par(leading:6.8pt,spacing:6.8pt,first-line-indent:0pt)
        show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:(e.level - 1)*12pt),{
          let prefix=if e.element.func()==heading and e.level==1 and e.element.supplement==ap{[#ap #counter(heading).at(e.element.location()).first():]}else{e.prefix()}
          [#prefix#if has(prefix){h(4pt)}#e.body() #box(width:1fr,e.fill) #e.page()]
        }))
        outline(title:none,depth:3)
      })
    }
    if has(at("abbreviations")){front(tr([Symboli- ja termiluettelo],[List of symbols and terms]),at("abbreviations"))}
    for (t,k) in ((tr([Kuvaluettelo],[List of Figures]),image),(tr([Taulukkoluettelo],[List of Tables]),table)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(leading:6.8pt,spacing:6.8pt,first-line-indent:0pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")) or ai-required{
    next()
    set page(numbering:"1",header:context align(right,counter(page).display("1")),footer:none,header-ascent:5pt)
    if has(at("body")){
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:tr([Luku],[Chapter]))
      show heading.where(level:1):h=>{if get("chapter_break")=="page"{next()};h}
      show heading.where(level:2):set heading(supplement:tr([Alaluku],[Section]))
      show heading.where(level:3):set heading(supplement:tr([Alaluku],[Section]))
      show heading.where(level:4):set heading(supplement:tr([Alaluku],[Section]))
      v(60pt)
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      next()
      show heading:set block(width:100%,above:0pt,below:36pt,sticky:true)
      heading(level:1,numbering:none,tr([Lähteet],[References]))
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:0pt,leading:1.8pt,entry-spacing:13.8pt)}else{at("bib_manual")}
    }
    if has(at("appendix")) or ai-required{
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:ap)
      show heading.where(level:1):h=>{
        next()
        block(width:100%,above:0pt,below:36pt,sticky:true,strong([#ap #counter(heading).at(h.location()).first(): #h.body]))
      }
      if ai-required{
        heading(level:1,tr([Tekoälyn käyttö opinnäytetyössä],[Use of artificial intelligence (AI) in the thesis]))
        if has(at("ai-declaration")){at("ai-declaration")}
        else{
          let used=get("ai_use")
          let answer=if used=="yes"{tr([Kyllä],[Yes])}else if used=="no"{tr([Ei],[No])}else{tr([Kyllä / Ei],[Yes / No])}
          [1. #tr([Olen käyttänyt tekoälysovelluksia opinnäytetyössäni:],[I have used AI tools in my thesis:]) #answer]
          if used!="no"{
            parbreak()
            [2. #tr([Opinnäytetyöprosessissa käyttämäni tekoälysovellukset:],[AI tools used in my thesis process:])]
            if has(get("ai_tools")){parbreak();get("ai_tools")}
            parbreak()
            [3. #tr([Tekoälyn käyttötarkoitukset:],[Purposes for which I used AI tools:])]
            if has(get("ai_purposes")){parbreak();get("ai_purposes")}
            parbreak()
            [4. #tr([Kohdat, joissa tekoälyllä on ollut merkittävä vaikutus:],[Sections in which AI significantly influenced the work:])]
            if has(get("ai_impact")){parbreak();get("ai_impact")}
          }
          parbreak()
          strong(tr(
            [Olen itse lukenut käyttämäni lähteet ja referoinut niitä omin sanoin. Ymmärrän, että olen täysin vastuussa koko opinnäytetyöni sisällöstä – myös kohdista, joissa on hyödynnetty tekoälyä. Olen ilmoittanut kaiken tekoälyn käytön totuudenmukaisesti. Olen käyttänyt tekoälyä vain sellaiseen aineistoon, jonka käsittely tekoälyllä on sallittua, ja varmistanut tarvittavat luvat työn tilaajalta tai aineiston oikeudenhaltijalta. Tiedostan, että tekoälyn väärinkäyttö on vilppiä ja hyväksyn mahdollisen vilppikäsittelyn ME1216.],
            [I have personally read the sources I have used and paraphrased them in my own words. I understand that I am fully responsible for the entire content of my thesis, including the parts in which AI has been used. I have reported all use of AI truthfully. I have used AI only with material whose processing by AI is permitted and have ensured that I have obtained the necessary permissions from the client or the rights holder. I acknowledge that misuse of AI constitutes fraud and accept that it may lead to fraud proceedings under procedural instruction ME1216.]
          ))
        }
      }
      if has(at("appendix")){
        if not nodes(at("appendix")).any(root){heading(level:1,tr([Lisäaineisto],[Supplementary material]))}
        at("appendix")
      }
    }
  }
  }
}
