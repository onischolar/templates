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
  let author=names.join(", ")
  let master=get("document_kind")=="master"
  let kind=if master{tr("Opinnäytetyö, ylempi AMK","Master’s thesis")}else{tr("Opinnäytetyö, AMK","Bachelor’s thesis")}
  let work=("abstract","abstract-en","acknowledgements","body","bibliography","bib_manual","appendix","abbreviations").any(k=>has(at(k)))
  set document(title:meta.title,author:names)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let uni=tr([Laurea-ammattikorkeakoulu],[Laurea University of Applied Sciences])
  set text(font:("Aptos",)+latin-sans,size:11pt,lang:la,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:17.5pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:11pt,weight:"regular")
  show heading:set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:36pt,below:17.5pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:18pt,below:17.5pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:18pt,below:17.5pt,sticky:true)
  show heading.where(level:4):set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:5):set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set figure(numbering:"1",gap:5pt)
  show figure:set align(left)
  show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Kuvio],[Figure]))
  show figure.caption:it=>context if it.kind in (image,table){
    block(width:100%,sticky:true,{
      set text(size:11pt)
      set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
      align(left,[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering):]} #it.body])
    })
  }else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,stroke:.5pt)
  show table:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  let center-line(b,size:11pt,weight:"regular")=align(center,block(width:100%,text(size:size,weight:weight,b)))
  set page(paper:"a4",margin:(left:20mm,right:10mm,top:68mm,bottom:15mm),numbering:none)
  place(top+left,dy:-54mm,image("laurea-logo.png",width:85pt,alt:"Laurea University of Applied Sciences logo"))
  {
    set par(leading:4pt,spacing:4pt)
    v(36pt)
    center-line(meta.title,size:24pt)
    if has(author){v(24pt);center-line(author)}
    v(1fr)
    center-line([#if has(get("year")){[#get("year") ]}#text(size:14pt,[Laurea])])
    v(104pt)
  }
  if work{
    next()
    set page(margin:(left:40mm,right:20mm,top:27mm,bottom:15mm))
    {
      set par(leading:4pt,spacing:5pt)
      v(25pt)
      strong(uni)
      v(140pt)
      center-line(meta.title,size:11pt)
      v(1fr)
      align(right,block(width:38%,{
        set align(left)
        if has(author){author;parbreak()}
        if has(get("programme")){get("programme");parbreak()}
        tr([Opinnäytetyö],[Thesis])
        if has(get("date")){parbreak();get("date")}
      }))
      v(16pt)
    }
    let front(t,b,listed:false)={
      next()
      show heading:set block(width:100%,above:0pt,below:36pt,sticky:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    let abstractpage(isfi,b)={
      next()
      set text(lang:if isfi{"fi"}else{"en"})
      set par(leading:2pt,spacing:13pt,first-line-indent:0pt,justify:false)
      let ar(f,e)=if isfi{f}else{e}
      let other=fi and not isfi
      let t=if other and has(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
      let prog=if other{get("programme_en")}else{get("programme")}
      let deg=if other{get("degree_en")}else{get("degree")}
      v(25pt)
      {
        show heading:set block(width:100%,above:0pt,below:0pt,sticky:true)
        grid(columns:(1fr,85pt),align:(left,right),gutter:12pt,
          strong(ar([Laurea-ammattikorkeakoulu],[Laurea University of Applied Sciences])),
          heading(level:1,numbering:none,outlined:false,strong(ar([Tiivistelmä],[Abstract])))
        )
      }
      if has(prog){prog;parbreak()}
      if has(deg){deg;parbreak()}
      else{if master{ar([Ylempi AMK],[Master’s degree])}else{ar([AMK],[Bachelor’s degree])};parbreak()}
      v(12pt)
      if has(author){author;parbreak()}
      t
      parbreak()
      if has(get("year")){
        grid(columns:(auto,1fr,auto,auto),align:left,gutter:12pt,ar([Vuosi],[Year]),get("year"),ar([Sivumäärä],[Number of pages]),context counter(page).final().first())
      }else{
        align(right,[#ar([Sivumäärä],[Number of pages]): #context counter(page).final().first()])
      }
      line(length:100%,stroke:.6pt)
      v(14pt)
      b
      let kws=if other{meta.at("keywords_en_list",default:())}else{meta.keywords_list}
      if kws.len()>0{parbreak();[#ar([Asiasanat],[Keywords]): #kws.join(", ")]}
    }
    if has(at("abstract")){
      abstractpage(fi,{
        at("abstract")
        if not fi and has(at("abstract-en")){parbreak();at("abstract-en")}
      })
    }
    if fi and has(at("abstract-en")){abstractpage(false,at("abstract-en"))}
    if not fi and not has(at("abstract")) and has(at("abstract-en")){abstractpage(false,at("abstract-en"))}
    if named and has(at("acknowledgements")){front(tr([Kiitokset],[Acknowledgements]),at("acknowledgements"))}
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")){
      front(tr([Sisällys],[Contents]),{
        set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt)
        outline(title:none,depth:3,indent:20pt)
      })
    }
    if has(at("abbreviations")){front(tr([Lyhenteet],[Abbreviations]),at("abbreviations"))}
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")){
    next()
    set page(numbering:"1",footer:none,header:context {
      let starts=query(<oni-laurea-body-start>)
      if starts.len()>0{align(right,str(here().page() - starts.first().location().page() + 1))}
    },header-ascent:18pt)
    counter(page).update(1)
    [#metadata(none)<oni-laurea-body-start>]
    if has(at("body")){
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:tr([Luku],[Chapter]))
      show heading.where(level:2):set heading(supplement:tr([Alaluku],[Section]))
      show heading.where(level:3):set heading(supplement:tr([Alaluku],[Section]))
      show heading.where(level:4):set heading(supplement:tr([Alaluku],[Section]))
      show heading.where(level:5):set heading(supplement:tr([Alaluku],[Section]))
      v(36pt)
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front(tr([Lähteet],[References]),{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:0pt,leading:2pt,entry-spacing:13pt)}else{at("bib_manual")}
      },listed:true)
    }
    for (t,k) in ((tr([Kuviot],[Figures]),image),(tr([Taulukot],[Tables]),table)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt);outline(title:none,target:figure.where(kind:k))},listed:true)
      }
    }
    let ap=tr([Liite],[Appendix])
    if has(at("appendix")){
      front(tr([Liitteet],[Appendices]),{
        context for h in query(heading.where(level:1,supplement:ap)){
          link(h.location(),[#ap #counter(heading).at(h.location()).first(): #h.body #box(width:1fr,repeat[.]) #counter(page).at(h.location()).first()])
          parbreak()
        }
      },listed:true)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:ap,outlined:false)
      show heading.where(level:1):h=>{
        next()
        block(width:100%,above:0pt,below:17.5pt,sticky:true,[#ap #counter(heading).at(h.location()).first(): #h.body])
      }
      if not nodes(at("appendix")).any(root){heading(level:1,tr([Lisäaineisto],[Supplementary material]))}
      at("appendix")
    }
  }
  }
}
