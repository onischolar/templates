#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k) = meta.at(k, default: "")
  let some(x) = x not in (none,"",[],())
  let blind = get("is_blind") == true
  let aa = if blind { () } else { meta.at("authors", default: ()) }
  let nm(a) = if some(a.at("name_en",default:"")) { a.name_en } else { a.name }
  let units(a) = a.at("affiliation_list", default: ()).filter(u=>some(u.name))
  let all = aa.map(units).flatten()
  let keys = all.map(u=>u.name).dedup()
  let unit(k) = {
    let match = all.filter(u=>u.name==k)
    let e=match.find(u=>some(u.at("name_en", default:"")))
    if e==none {k} else {e.name_en}
  }
  let em(s)=link("mailto:"+s, s.replace(regex("[@._+-]"), m=>m.text+str(sym.zws)))
  let iscorr(a)=a.at("corresponding",default:false)==true
  let corr=aa.find(iscorr)
  let addr(a)=a.at("postal_address",default:"")
  let profiles(a)={
    let mail=a.at("email",default:"")
    let orcid=a.at("orcid",default:"")
    let address=addr(a)
    let p=()
    if some(address) { p.push(text(address)) }
    if some(mail) {p.push([e-mail: #em(mail)])}
    if some(orcid) {
      let id=orcid.replace(regex("^https?://orcid.org/"),"")
      p.push(link("https://orcid.org/"+id,"orcid.org/"+id))
    }
    p.join("; ")
  }
  let refs(k)=label("tp-unit-"+str(keys.position(u=>u==k)+1))
  let serif=latin-serif.at(1)
  let at(body,n:11pt)=text(font:serif,size:n,top-edge:n,bottom-edge:0pt,body)
  let lead=1.65pt
  let wid=160mm
  let hdr-auth=if blind {""} else if some(get("running_authors")) { get("running_authors") } else { aa.map(nm).join(", ") }
  let hdr-title=if some(get("running_title")) { get("running_title") } else {meta.title}
  let fit(s,w)=measure(at(s),width:w).height <= 11pt
  set document(title:meta.title,author:aa.map(nm))
  set page("a4",margin:(x:25mm,top:96.4pt,bottom:25mm),header-ascent:15.04pt,header:context {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let n=counter(page).get().first()
    if n==1 {
      set par(leading:3.88pt,spacing:3.88pt)
      move(dy:14.88pt,at([TRANSPORT PROBLEMS\ PROBLEMY TRANSPORTU]))
    }
    else if calc.even(n) {
      grid(columns:(auto,1fr),gutter:10pt,at(str(n)),align(right,if some(hdr-auth) and fit(hdr-auth, wid - 24pt) {at(hdr-auth)}))
    } else {
      grid(columns:(1fr,auto),gutter:10pt,if fit(hdr-title,wid - 24pt) {at(hdr-title)},at(str(n)))
    }
  })
  set text(font:serif,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:7.5mm,all:true),leading:lead,spacing:lead)
  let first(x)=if x==1 {22pt} else {11pt}
  let head(body,level:1)=block(width:100%,above:first(level),below:11pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    strong(at(body))
  })
  set heading(numbering:"1.1.")
  show heading:it=>context {
    let ns=counter(heading).at(it.location())
    let px=if it.numbering==none {[]} else {[#numbering(it.numbering,..ns) ]}
    head(px+if it.level==1 {upper(it.body)} else {it.body},level:it.level)
  }
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set text(size:12pt,top-edge:12pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.supplement==[Table],{
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    at([#it.supplement #it.counter.display(it.numbering)#if it.supplement==[Fig.] [. ] else [ ]#it.body],n:10pt)
  })
  set table(stroke:.5pt,inset:(x:4pt,y:3pt))
  show table:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table:set text(size:10pt,top-edge:10pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    v(27.24pt)
    let kw=meta.at("keywords_list",default:())
    if kw.len()>0 {
      block(width:100%,below:14.2pt,align(right,[#emph([Keywords:]) #kw.join("; ")]))
    }
    if aa.len()>0 {
      let marked=()
      let first-row=()
      for a in aa {
        let marks=()
        for k in units(a).map(u=>u.name).dedup() {
          let target=refs(k)
          if marked.contains(k) { marks.push(footnote(target)) }
          else {
            let assoc=aa.filter(x=>units(x).any(u=>u.name==k))
            let parts=assoc.map(x=>profiles(x)).filter(some).dedup()
            let n = str(keys.position(x=>x==k)+1)
            marks.push([#footnote(numbering:_=>n,[#unit(k)#if parts.len()>0 {[; #parts.join("; ")]}])#target])
            marked.push(k)
          }
        }
        if a==corr {
          let eml=a.at("email",default:"")
          marks.push(footnote(numbering:_=>"*",[Corresponding author.#if some(eml) { [ E-mail: #em(eml)] }]))
        }
        first-row.push(strong(nm(a))+marks.sum(default:[]))
      }
      block(width:100%,below:26.84pt,first-row.join(", "))
    }
    block(width:100%,below:14.92pt,sticky:true,strong(at(upper(meta.title),n:13pt)))
    if "abstract" in slots {
      block(width:100%,below:27pt,{
        set par(justify:true,first-line-indent:0pt,leading:lead,spacing:lead)
        pad(x:7.5mm,[#h(5mm)#strong([Summary.]) #slots.abstract])
      })
    }
  }
  slots.body
  if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
  if slots.bibliography not in (none,[],[ ]) {
    head([References])
    set par(first-line-indent:0pt)
    {(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)}}
  }
  if "appendix" in slots {head([Appendix]);slots.appendix}
}
