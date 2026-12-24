
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let ns=get("display_names").split("\n")
  let ranks=get("academic_titles").split("\n")
  let name(i,a)={
    let n=ns.at(i,default:"")
    if has(n){n}else if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  }
  let names=au.enumerate().map(((i,a))=>name(i,a))
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let ft(b,p:11pt,w:"regular",i:"normal")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,b)
  let lead=1.65pt
  let run-title=if has(get("running_title")){get("running_title")}else{meta.title}
  let run-author=if blind{""}else if has(get("running_authors")){get("running_authors")}else{names.join(", ")}
  set document(title:meta.title,author:names)
  set text(font:latin-serif,lang:"en",region:"GB",size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(paper:"a4",margin:(x:40mm,y:50mm),header-ascent:0%,footer-descent:0%,
    header:context{
      let p=counter(page).get().first()
      if p==1{
        place(top+left,dy:34.8pt,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:15pt),{
          set par(justify:false,leading:1.55pt,spacing:1.55pt)
          align(center,ft("Economic Computation and Economic Cybernetics Studies and Research",p:10pt))
        }))
      }else{
        let even=calc.rem(p,2)==0
        let s=if even{run-author}else{run-title}
        if has(s){
          place(top+left,dy:34.8pt,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3.4pt),{
            set par(justify:false,leading:1.55pt,spacing:1.55pt)
            align(if even{left}else{right},ft(s,p:10pt))
          }))
        }
      }
    },
    footer:context{
      let p=counter(page).get().first()
      if p>1{place(top+(if calc.rem(p,2)==0{left}else{right}),dy:94.1pt,ft(str(p),p:10pt))}
    })
  for (i,a) in au.enumerate(){
    let r=a.at("academic_title",default:ranks.at(i,default:""))
    let e=a.at("email",default:"")
    let cor=a.at("corresponding",default:false)
    block(width:100%,above:if i==0{0pt}else{11.55pt},below:1.55pt,sticky:true,ft([
      #name(i,a)#if has(r){[, #r]}#if cor{[ (corresponding author)]}
    ],p:10pt,w:"bold"))
    if has(e){block(width:100%,above:0pt,below:1.55pt,ft(mail(e),p:10pt))}
    for u in own(a).dedup(key:u=>u.name){
      block(width:100%,above:0pt,below:1.55pt,ft(unit(u),p:10pt))
    }
  }
  block(width:100%,above:if au.len()>0{24.4pt}else{0pt},below:18.5pt,sticky:true,ft(meta.title,p:14pt,w:"bold"))
  let ab=slots.at("abstract",default:none)
  let kw=get("keywords_list",d:())
  let jel=get("jel_classification")
  block(width:100%,below:10pt,breakable:true,{
    set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(leading:1.55pt,spacing:1.55pt)
    if has(ab){block(width:100%,below:11.55pt,[#strong[Abstract.] #emph(ab)])}
    if kw.len()>0{block(width:100%,below:11.55pt,[#strong[Keywords]: #emph(kw.join(", "))])}
    if has(jel){block(width:100%,below:0pt,[#strong[JEL Classification:] #jel])}
  })
  set par(first-line-indent:(amount:7.5mm,all:true))
  set heading(numbering:(..args)=>{
    let a=args.pos()
    a.map(str).join(".")+if a.len()==1{"."}else{""}
  })
  let head(b)=block(width:100%,above:12.65pt,below:12.65pt,sticky:true,{
    set par(first-line-indent:0pt)
    align(left,strong(b))
  })
  show heading:k=>head([
    #if k.numbering!=none{counter(heading).display(k.numbering);h(.4em)}
    #k.body
  ])
  set figure(placement:none,gap:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>align(center,ft(if c.numbering==none{c.body}else{[#c.supplement #c.counter.display(c.numbering). #c.body]},p:10pt,w:"bold"))
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:1.5pt))
  show table:t=>{
    set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    let ps=t.fields()
    if not ("stroke" in ps){
      let _=ps.remove("children")
      table(..ps,..range(1,t.columns.len()).map(x=>table.vline(x:x,stroke:.5pt)),..t.children)
    }else{t}
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  slots.body
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){head("Acknowledgements");ack;parbreak()}
  let rr=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    head("References")
    set par(first-line-indent:0pt)
    slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"grid",entries:rr,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){slots.appendix}
}
