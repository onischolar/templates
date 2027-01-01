#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let named=not blind
  let aa=if named {meta.authors}else{()}
  let f(k)=meta.at(k,default:none)
  let present(x)=x!=none and x!="" and x!=[]
  let af(a)=a.at("affiliation_list",default:()).map(u=>{
    let other=u.at("name_en",default:"")
    let name=u.at("name",default:"")
    if present(other) {other}else{name}
  }).filter(present).dedup()
  let units=aa.map(af).flatten().dedup()
  let marks(a)=af(a).map(u=>numbering("a",units.position(k=>k==u)+1)).join(",")
  let mail(a)=a.at("email",default:"")
  let corresponding(a)=a.at("corresponding",default:false)
  let contacts=aa.filter(corresponding)
  let mode=f("document")
  let title-only=mode=="title-page"
  let show-front=(named and mode!="main" and aa.len()>0) or title-only
  let append=slots.at("appendix",default:none)
  let items=slots.at("end_matter_floats",default:none)
  let contact=f("contact_address")
  let titles=slots.at("contributors",default:none)
  let tags=f("subject_codes")
  let keywords=meta.at("keywords_list",default:())
  set document(title:if present(meta.title){meta.title}else{"Untitled manuscript"},author:aa.map(a=>a.name))
  let ser=latin-serif
  set page(paper:"a4",margin:(y:25mm,x:30mm),numbering:none)
  set text(font:ser,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:36pt)
  let flow(body,s:12pt,p:20.7pt,above:0pt,below:0pt,l:0pt,r:0pt)=block(above:above,below:below,pad(left:l,right:r,[
    #set text(size:s,top-edge:s,bottom-edge:0pt)
    #set par(leading:p - s,spacing:p - s,justify:false,first-line-indent:0pt)
    #body
  ]))
  let main-title()=flow(strong(meta.title),s:14pt,p:24.15pt,below:6pt)
  let h-style(d)=if d.level==1 {strong(d.body)}else if d.level==2 {strong(emph(d.body))}else {text(weight:"regular",style:"italic",d.body)}
  set heading(numbering:none)
  show heading:it=>{
    if it.level>=4 {text(weight:"regular",style:"italic",[#it.body.])}
    else {block(sticky:true,flow(h-style(it),p:20.7pt,above:18pt,below:14pt,r:28.35pt))}
  }
  show ref:it=>{
    let e=it.element
    if it.form=="normal" and e!=none and e.func()==heading {link(e.location(),e.body)}else{it}
  }
  let runs(c)={
    if not c.has("children"){return c}
    let aa=c.children
    let cx=(context []).func()
    let skip=0
    let usable(n)=n.func()!=cx and n!=[] and n!=[ ]
    let inline(n)=n.func() in (text,strong,emph,ref,cite,link)
    for (i,x) in aa.enumerate(){
      if i < skip {continue}
      if x.func()==heading and x.depth>=4 {
        let tail=aa.slice(i+1)
        let j=tail.position(usable)
        let start=if j!=none and tail.at(j).func()==parbreak {j+1}else{0}
        let items=tail.slice(start)
        let first=items.find(usable)
        if first!=none and inline(first) {
          let cut=items.position(k=>k.func() in (parbreak,heading,figure,table,list,enum,math.equation))
          let n=if cut==none {items.len()}else{cut}
          block(above:18pt,below:0pt,breakable:true,{
            set par(first-line-indent:0pt)
            x
            h(.33em)
            items.slice(0,n).join()
          })
          skip=i+1+start+n
        }else{block(above:18pt,below:0pt,{set par(first-line-indent:0pt);x})}
      }else{x}
    }
  }
  show quote.where(block:true):it=>flow(it.body,s:11pt,p:19pt,above:12pt,below:18pt,l:35.45pt,r:21.25pt)
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(sticky:it.kind == table,width:100%,align(left,flow([
    #it.supplement #if it.numbering!=none {it.counter.display(it.numbering)}. #it.body
  ],p:20.7pt,above:12pt)))
  set footnote.entry(indent:24.1pt)
  show footnote.entry:set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  let identity()={
    if aa.len()>0 {
      flow(aa.map(a=>[
        #a.name#if marks(a)!="" or corresponding(a) {super([#marks(a)#if corresponding(a) {[\*]}])}
      ]).join([, ],last:[ and ]),s:14pt,p:24.15pt,above:21pt)
      if units.len()>0 {
        flow(emph(units.enumerate().map(y=>[#super(numbering("a",y.at(0)+1))#y.at(1)]).join([; ])),above:22pt)
      }
      for a in contacts {
        if present(mail(a)) or present(contact) {
          flow([\*#a.name#if present(contact){[, #contact]}#if present(mail(a)){[, #link("mailto:"+mail(a),mail(a))]}],above:21pt)
        }
      }
      if contacts.len()==0 and present(contact) {flow(contact,above:12pt)}
    }
    if named and present(titles) {flow(titles,s:11pt,p:19pt,above:21pt)}
  }
  if show-front {
    main-title()
    if named{identity()}
    if not title-only {pagebreak()}
  }
  if not title-only {
    main-title()
    if named and mode=="main"{identity()}
    let abs=slots.at("abstract",default:none)
    if present(abs){flow(abs,s:11pt,p:19pt,above:27pt,below:17pt,l:36pt,r:28.35pt)}
    if keywords.len()>0 {flow([Keywords: #keywords.join("; ")],s:11pt,p:19pt,above:18pt,below:18pt,l:36pt,r:28.35pt)}
    if present(tags){flow(tags,s:11pt,p:19pt,l:36pt,r:28.35pt)}
    runs(slots.body)
    let ack=slots.at("acknowledgements",default:none)
    if named and present(ack) {flow([#strong[Acknowledgements]#linebreak()#ack],s:11pt,p:19pt,above:6pt)}
    let declaration=slots.at(if named{"declaration"}else{"anonymous_declaration"},default:none)
    if present(declaration) {flow(declaration,s:11pt,p:19pt,above:6pt)}
    let funding=slots.at(if named{"funding"}else{"anonymous_funding"},default:none)
    if present(funding) {flow(funding,s:11pt,p:19pt,above:6pt)}
    let data=slots.at(if named{"data_availability"}else{"anonymous_data_availability"},default:none)
    if present(data) {flow(data,s:11pt,p:19pt,above:6pt)}
    if present(slots.at("bib_manual",default:none)) or slots.bib_entries.len()>0 {
       flow(strong[References],above:12pt,below:3pt)
       set par(leading:8.7pt,spacing:8.7pt)
       set block(spacing:6pt)
       ({render-bib(slots.at("bib_manual", default: none), hanging-indent:36pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",hanging-indent:36pt,entries:slots.bib_entries)}})
    }
    if present(append) {append}
    if present(items) {pagebreak(weak:true);items}
  }
}
