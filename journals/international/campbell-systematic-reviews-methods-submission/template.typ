#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(stroke:(x:none,y:.5pt),inset:5pt)
  let title()=block(width:100%,above:6pt,below:12pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))
  let sec(t,c)=if has(c){heading(level:1,numbering:none,t);c}
  let sub(t,c)=if has(c){heading(level:2,numbering:none,t);c}
  let author-info()=if not meta.is_blind{
    for a in authors{
      block(width:100%,below:5pt,sticky:true,[#strong(a.name) #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}])
      for u in a.at("affiliation_list",default:()){if has(u.name){block(u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none or has(g("correspondence_address")) or has(g("correspondence_phone")){
      heading(level:1,numbering:none)[Corresponding author]
      if corr!=none{block(corr.name);if has(corr.at("email",default:"")){block(corr.email)}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      if has(g("correspondence_phone")){block([Phone: #g("correspondence_phone")])}
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let ai=safe("ai-disclosure")
  let ack(has-method:false)={
    let a=if meta.is_blind{none}else{s("acknowledgements")}
    let f=safe("funding")
    if has(a) or has(f) or (not has-method and has(ai)){
      heading(level:1,numbering:none)[Acknowledgments]
      if has(a){a}
      sub([Funding],f)
      if not has-method{sub([AI disclosure],ai)}
    }
  }
  let declarations()={
    sec([Author Contributions (CRediT)],safe("author-contributions"))
    let fields=(
      ([Ethical approval / IRB statement],"ethics-statement"),
      ([Consent to participate],"consent-participate"),
      ([Consent for publication],"consent-publication"),
      ([Conflict of interest],"competing-interests"),
      ([Data availability statement],"data-availability"),
    )
    if not meta.is_blind or fields.any(x=>has(safe(x.last()))){
      heading(level:1,numbering:none)[Statements and Declarations]
      for (h,k) in fields{
        if has(safe(k)) or (not meta.is_blind and k in ("ethics-statement","competing-interests","data-availability")){
          heading(level:2,numbering:none,h)
          if has(safe(k)){safe(k)}
        }
      }
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let bib()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.5em)}
  if part=="cover-letter"{title();if not meta.is_blind{sec([Cover letter],s("cover-letter"))};return}
  if part=="supplement"{title();sec([Supplementary material],s("supplement"));return}
  title()
  author-info()
  if part=="complete"{sec([Abstract],s("abstract"))}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  let b=s("body")
  let ch=if has(b){b.fields().at("children",default:(b,))}else{()}
  let methods=ch.position(x=>x.func()==heading and x.body in ([Methods],[Method],[Methodology],[Materials and Methods],[Materials and methods]))
  if methods==none or not has(ai){if has(b){b}}
  else{
    let h=ch.at(methods)
    let after=range(methods+1,ch.len()).find(i=>ch.at(i).func()==heading and ch.at(i).fields().at("depth",default:1)<=h.fields().at("depth",default:1))
    let end=if after==none{ch.len()}else{after}
    ch.slice(0,end).join()
    heading(level:calc.min(h.fields().at("depth",default:1)+1,6),numbering:none)[AI disclosure]
    ai
    ch.slice(end).join()
  }
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  ack(has-method:methods!=none)
  declarations()
  bib()
  appendix()
  if part=="complete"{sec([Supplementary material],s("supplement"));if not meta.is_blind{sec([Cover letter],s("cover-letter"))}}
}
