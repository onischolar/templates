#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={

  set footnote(numbering: page-footnotes("①"))
  let named=not meta.at("is_blind",default:false)
  let a=if named{meta.at("authors",default:())}else{()}
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let units=a.map(p=>p.at("affiliation_list",default:())).flatten().filter(u=>has(u.name))
  let keys=units.map(u=>u.name).dedup()
  let index(k)=str(keys.position(x=>x==k)+1)
  let title(x,font:zh-sans,size:18pt)=if has(x){
    block(width:100%,sticky:true,below:8pt,align(center,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      text(font:font,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,x)
    }))
  }
  let label-line(k,x,font:zh-serif,sz:11pt,before:0pt)=if has(x){
    block(width:100%,above:before,below:5pt,{
      set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      [#strong(k)#x]
    })
  }
  let subtitle(x)=block(sticky:true,above:11pt,below:6pt,{
    set par(first-line-indent:0pt,justify:false)
    text(font:zh-sans,size:14pt,weight:"bold",x)
  })
  let cn-profiles()=if a.len()>0{
    let names=a.filter(p=>has(p.name)).map(p=>{
      let ids=p.at("affiliation_list",default:()).map(u=>u.name).filter(k=>k in keys).dedup()
      [#p.name#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}]
    }).join("　")
    let org=keys.map(k=>[#if keys.len()>1{index(k)+". "}#k])
    block(width:100%,sticky:true,below:5pt,align(center,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      text(font:zh-kai,size:12pt,names)
    }))
    if org.len()>0{
      block(width:100%,sticky:true,below:8pt,align(center,{
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
        text(size:10.5pt,[（#org.join("；")）])
      }))
    }
  }
  let author-page()={
    title(meta.title)
    for x in a{
      label-line([作者：],x.name,before:6pt)
      let own=x.at("affiliation_list",default:()).filter(y=>has(y.name)).dedup(key:y=>y.name)
      label-line([单位：],own.map(y=>y.name).join("；"))
      let mail=x.at("email",default:"")
      if has(mail){label-line([电子邮箱：],link("mailto:"+mail,mail))}
    }
    label-line([作者简介：],val("author_bio"))
    label-line([联系地址和邮编：],val("postal_address"))
    label-line([联系电话：],val("phone_number"))
    label-line([基金项目：],val("funding"))
  }
  let refs=slots.at("bib_entries",default:())
  let style=val("style")
  let note-style=has(style) and (style.contains("（注释）") or style.contains("%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89"))
  // In note mode the first rendered citation is the reference target, not an absent reference list.
  let refs-in-notes=refs.map(r=>label(r.target))
  let seen=state("ecnu-note-citations",())
  show link: it=>if note-style and it.dest in refs-in-notes{context{
    if it.dest in seen.get(){it}
    else{
      seen.update(xs=>xs+(it.dest,))
      [#metadata(none)#it.dest#it.body]
    }
  }}else{it}
  let leading=6pt
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  set heading(numbering:(..n)=>{
    let levels=n.pos()
    numbering(if levels.len()==1{"一　"}else if levels.len()==2{"（一）"}else if levels.len()==3{"1."}else{"（1）"},levels.last())
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,weight:"bold")
  show quote.where(block:true):q=>block(inset:(left:2em),above:6pt,below:6pt,{
    set text(font:zh-kai)
    set par(first-line-indent:(amount:2em,all:true))
    q.body
  })
  set figure(gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let step=text.size+par.leading
    if it.placement==none{block(above:step,below:step,it)}
    else{set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(stroke:(x:none,y:.5pt),align:center,inset:(x:3pt,y:3pt))
  
  set footnote.entry(clearance:6pt,gap:4pt,indent:0pt,separator:line(length:30%,stroke:.45pt))
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  if named and val("output")=="author-info"{author-page()}
  else{
    title(meta.title)
    cn-profiles()
    label-line([摘　要：],part("abstract"))
    label-line([关键词：],meta.at("keywords_list",default:()).join("；"))
    v(6pt)
    part("body")
    if has(part("appendix")){{
      let ap-content=part("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
    if named and has(part("acknowledgements")){subtitle([致谢]);part("acknowledgements")}
    if not note-style and (refs.len()>0 or has(part("bibliography"))){
      subtitle([参考文献表])
      slots.at("bib_manual", default: none)
      if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:1.8em,leading:5pt,entry-spacing:5pt)}
    }
    let keywords=meta.at("keywords_en_list",default:()).join("; ")
    if has(val("title_en")) or has(part("abstract-en")) or has(keywords){
      pagebreak(weak:true)
      title(val("title_en"),font:latin-serif,size:17pt)
      label-line([Abstract: ],part("abstract-en"),font:latin-serif)
      label-line([Keywords: ],keywords,font:latin-serif)
    }
    if named and (a.len()>0 or ("author_bio","funding","postal_address","phone_number").map(val).any(has)){
      pagebreak(weak:true)
      author-page()
    }
  }
}
