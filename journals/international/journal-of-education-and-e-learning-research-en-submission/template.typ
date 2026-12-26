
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
  let has(v)=v not in (none,"",[],())
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(p=>has(p.name))
  let lead=1.8pt
  let head(b)=block(width:100%,sticky:true,above:10pt,below:2pt,strong(b))
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:au.map(nm))
  set page(paper:"a4",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
  block(width:100%,below:12pt,sticky:true,align(center,text(size:14pt,top-edge:14pt,weight:"bold",meta.title)))
  if au.len()>0{
    let us=au.map(own).flatten()
    let ids=us.map(u=>u.name).dedup()
    block(width:100%,below:4pt,align(center,au.map(a=>{
      let nums=own(a).map(u=>u.name).dedup().map(k=>str(ids.position(x=>x==k)+1))
      [#strong(nm(a))#if ids.len()>1 and nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false){super("*")}]
    }).join(", ")))
    for (i,k) in ids.enumerate(){
      let u=us.find(x=>x.name==k and has(x.at("name_en",default:"")))
      block(width:100%,above:0pt,below:lead,align(center,[#if ids.len()>1{super(str(i+1));h(.2em)}#if u==none{k}else{u.name_en}]))
    }
    for a in au{
      let e=a.at("email",default:"")
      let c=a.at("corresponding",default:false)
      if has(e) or c{
        block(width:100%,above:0pt,below:lead,align(center,[#if c{super("*");h(.2em)}#nm(a)#if c{[ (corresponding author)]}#if has(e){[: #mail(e)]}]))
      }
    }
  }
  let abs=slots.at("abstract",default:none)
  if has(abs){head("Abstract");abs;parbreak()}
  let ks=get("keywords_list",d:())
  if ks.len()>0{block(width:100%,above:6pt,[#strong[Keywords:] #ks.join("; ")])}
  let contrib=get("paper_contribution")
  if has(contrib){head("Contribution of this Paper to the Literature");contrib;parbreak()}
  set heading(numbering:none)
  show heading:e=>{
    let h=text(size:12pt,top-edge:12pt,weight:if e.level<=2{"bold"}else{"regular"},
      style:if e.level>=3{"italic"}else{"normal"},e.body)
    block(width:100%,sticky:true,above:if e.level==1{10pt}else{6pt},below:2pt,h)
  }
  set figure(placement:none,gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>{
    let b=if c.numbering==none{c.body}else{[#strong([#c.supplement #c.counter.display(c.numbering)])#linebreak()#emph(c.body)]}
    align(left,b)
  }
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:3pt))
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  {
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.body
  }
  let st(k,l,private:false)={
    let v=get(if blind and private{"anonymous_"+k}else{k})
    if has(v){head(l);v;parbreak()}
  }
  st("author_contributions","Author Contributions",private:true)
  st("ethics_statement","Institutional Review Board Statement",private:true)
  st("consent_statement","Informed Consent Statement",private:true)
  if not blind{st("funding_statement","Funding")}
  st("data_statement","Data Availability Statement",private:true)
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){head("Acknowledgments");ack;parbreak()}
  st("conflict_statement","Conflicts of Interest",private:true)
  st("ai_statement","AI Use Statement",private:true)
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
    head("References")
    block(width:100%,breakable:true,{
      set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
      set par(leading:1.65pt,spacing:1.65pt)
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:.5in,leading:1.65pt,entry-spacing:1.65pt)}
    })
  }
  if has(slots.at("appendix",default:none)){
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.appendix
  }
}
