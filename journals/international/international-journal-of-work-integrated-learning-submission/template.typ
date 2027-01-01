#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let font=("Palatino Linotype",..latin-serif)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:2.54cm,bottom:4.5cm,left:2.54cm,right:2.54cm),numbering:none,
    header:context{if counter(page).get().first()>1 and has(g("running_title")){align(center,text(size:7pt,g("running_title")))}})
  set text(font:font,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:10pt,justify:true,first-line-indent:0pt)
  show quote.where(block:true):q=>block(inset:(left:1cm),q.body)
  set heading(numbering:none)
  show heading:set text(font:font,size:10pt,weight:"regular")
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):it=>align(left,upper(it))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(inset:(left:1cm),below:0pt)
  show footnote.entry:set text(font:font,size:8pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(position:top,separator:[: ])
  show table: set par(leading:1.5pt,first-line-indent:0pt,justify:false)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:5pt,y:3pt))
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.5pt),t))
  show footnote.entry:f=>context{if not query(<ijwil-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-notes(c)=context{
    let start=here()
    counter("ijwil-table-note").update(0)
    {
      show footnote:f=>{
        counter("ijwil-table-note").step()
        context{
          let mark=numbering("a",counter("ijwil-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ijwil-table-note>]
        }
      }
      c
    }
    context{
      let notes=query(selector(<ijwil-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,inset:(left:1cm),above:3pt,align(left,text(size:8pt,[#super(m.value.mark) #m.value.body])))}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  let flo(p)={
    if p.title!=none{
      block(width:100%,inset:(left:1cm),above:10pt,below:5pt,sticky:true,align(left,[#if p.number!=none{[#upper(p.number): ]}#p.title]))
    }
    if p.translated!=none{block(width:100%,inset:(left:1cm),p.translated)}
    if p.kind==table{table-notes({p.body;if p.note!=none{block(width:100%,inset:(left:1cm),above:3pt,align(left,text(size:8pt,p.note)))};p.footnotes})}
    else{p.body;if p.note!=none{block(width:100%,inset:(left:1cm),above:3pt,align(left,text(size:8pt,p.note)))};p.footnotes}
  }
  show: oni-figures.with(layout:flo)
  let sec(t,c)=if has(c){heading(level:1,numbering:none,t);c}
  let title()=block(width:100%,above:6pt,below:10pt,sticky:true,align(center,{set par(leading:2.4pt,spacing:0pt);text(size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold",meta.title)}))
  let author-info()=if not meta.is_blind{
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(above:10pt,below:10pt,{
      set par(leading:1.5pt,spacing:0pt,justify:false)
      for (i,a) in authors.enumerate(){
        let item=[#upper(a.name)#if corr!=none and corr==a and has(a.at("email",default:"")){footnote([#a.name, #a.email])}]
        block(above:0pt,below:0pt,item)
        let aff=a.at("affiliation_list",default:())
        let next=authors.at(i+1,default:none)
        if next==none or next.at("affiliation_list",default:())!=aff{
          for u in aff{if has(u.name){block(above:0pt,below:0pt,emph(u.name))}}
        }
      }
    })
  }
  let abstract()=if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,stroke:(top:.25pt,bottom:.25pt),inset:(y:8pt),{
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(leading:1.5pt,spacing:10pt,justify:true)
      if has(s("abstract")){s("abstract")}
      if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    })
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.fields().at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"APPENDIX "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let bib()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:0pt,hanging-indent:1cm)}
  if part=="cover-letter"{title();if not meta.is_blind{sec([Cover letter],s("cover-letter"))};return}
  if part=="complete" and has(g("word_count")) and not meta.is_blind{block([Word count: #g("word_count")])}
  title()
  author-info()
  abstract()
  let e=safe("ethics-statement")
  let b=s("body")
  let ns=if has(b){b.fields().at("children",default:(b,))}else{()}
  let method=ns.position(x=>x.func()==heading and x.body in ([Methods],[Method],[Methodology],[Materials and Methods],[Materials and methods]))
  if method==none or not has(e){if has(b){b};if method==none{sec([Ethics approval],e)}}
  else{
    let h=ns.at(method)
    let after=range(method+1,ns.len()).find(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)<=h.fields().at("depth",default:1))
    let end=if after==none{ns.len()}else{after}
    ns.slice(0,end).join()
    heading(level:calc.min(h.fields().at("depth",default:1)+1,6),numbering:none)[Ethics approval]
    e
    ns.slice(end).join()
  }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if ((not meta.is_blind and has(s("acknowledgements"))) or has(safe("funding"))){
    heading(level:1,numbering:none)[Acknowledgments]
    if not meta.is_blind{s("acknowledgements")}
    if has(safe("funding")){safe("funding")}
  }
  sec([Disclosure and conflicts of interest],safe("competing-interests"))
  if has(b) or has(safe("ai-disclosure")) or g("ai_status")=="not-used"{
    heading(level:1,numbering:none)[Disclosure of the Use of Generative AI]
    if has(safe("ai-disclosure")){safe("ai-disclosure")}
    else if g("ai_status")=="not-used"{[Generative AI was not used.]}
  }
  bib()
  appendix()
  if part=="complete"{sec([Supplementary material],s("supplement"));if not meta.is_blind{sec([Cover letter],s("cover-letter"))}}
}
