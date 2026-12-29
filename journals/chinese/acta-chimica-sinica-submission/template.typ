#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let support=meta.at("manuscript_part",default:"main")=="supporting"
  let got(k)=meta.at(k,default:"");let val(a,k)=a.at(k,default:"")
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="")
  let units=authors.map(a=>aff(a).map(u=>u.name)).flatten().dedup()
  let corresponding=authors.filter(a=>val(a,"corresponding")==true)
  let block-zero(content)=block(breakable:true,{set par(first-line-indent:0pt);content})
  let low-heading(label)=heading(numbering:none,label)
  let people(en:false,locations:true)={
    let field=if en {"name_en"}else{"name"}
    let unitkey=if en {"affiliation_en"}else{"affiliation"}
    let group=authors.filter(a=>val(a,field)!="")
    if group.len()>0{
      align(center,block-zero(group.map(a=>{
        let marks-list=aff(a).map(u=>units.position(x=>x==u.name)).dedup().filter(i=>i!=none).map(i=>numbering("a",i+1))
        let nm=val(a,field)
        let marks=if units.len()>1 {marks-list.join(",")}else{""}
        let star=if a in corresponding {"*"}else{""}
        let tagged=[#nm#super(marks+star)]
        if nm.clusters().len() < 36 {box(tagged)}else{tagged}
      }).join(if en {"; "}else{"，"})))
      if locations {
        for (i,u) in units.enumerate(){
          let label=if not en{u}else{authors.map(aff).flatten().filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).filter(x=>x!="").at(0,default:"")}
          if label!="" {
            let out=[#if units.len()>1 {super(numbering("a",i+1));h(.35em)}#label]
            align(center,block-zero(text(size:10pt,style:if en {"italic"}else{"normal"},out)))
          }
        }
      }
    }
  }
  let end-ref=slots.bibliography
  let foot={
    let emails=corresponding.map(a=>val(a,"email")).filter(e=>e!="")
    if emails.len()>0 {[\* E-mail: #emails.map(e=>link("mailto:"+e,e)).join("; ")];linebreak()}
    if named and got("funding")!="" {[基金项目：#got("funding")];linebreak()}
    if named and got("funding_en")!="" {[Supported by #got("funding_en")]}
  }
  let footer=context {
    set text(font:zh-serif,size:8.5pt)
    if named and not support and counter(page).get().first()==1 and foot!=[] {align(left,foot)}
    align(center,counter(page).display(if support {"S1"}else{"1"}))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:17mm,top:26mm,bottom:26mm),footer:footer,columns:if support {1}else{2})
  set columns(gutter:8mm)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:2em,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-sans,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:9pt,below:5pt)
  set math.equation(numbering:if support {"(S1)"}else{"(1)"},supplement:[式],number-align:end)
  set footnote(numbering:n=>text(style:"italic",numbering("a",n)))
  show footnote.entry:set text(size:8.5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:if support {"S1"}else{"1"})
  show figure.where(kind:table):set figure(supplement:[表],numbering:if support {"S1"}else{"1"})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set text(size:9pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:9pt);show table:set par(first-line-indent:0pt,leading:4pt)
  set table(stroke:none,inset:(x:3pt,y:3pt))
  let citation-body=slots.body
  {
    show super:it=>{
      let b=it.body
      let raw=b.at("children",default:(b,)).map(x=>x.at("text",default:"")).join("")
      if raw.match(regex("^[0-9]+([,–-][ ]*[0-9]+)*$"))!=none{super([\[#b\]])}else{it}
    }
    let is-scheme(f)=f.caption!=none and f.caption.body in meta.at("scheme_titles",default:()).map(text)
    show figure.where(kind:image):f=>{
      if is-scheme(f) {
        show regex("^图$"):_=>[图式]
        show figure.caption.where(position:bottom): cap=>{
          show block.where(above:.35em): b=>if b.body.func()!=align {
            context text(size:9pt,lang:"en")[Scheme #cap.counter.display(cap.numbering) #b.body];parbreak()
          }else{b}
          cap
        }
        f
      }else{
        show figure.caption.where(position:bottom): cap=>{
          show block.where(above:.35em): b=>if b.body.func()!=align {
            context text(size:9pt,lang:"en")[Figure #cap.counter.display(cap.numbering) #b.body];parbreak()
          }else{b}
          cap
        }
        f
      }
    }
    show ref:r=>context {
      let t=query(r.target).at(0,default:none)
      if t!=none and t.func()==figure and t.kind in (image,table) and t.numbering!=none {
        let name=if t.kind==table {[表]}else if is-scheme(t){[图式]}else{[图]}
        let num=numbering(t.numbering,..counter(figure.where(kind:t.kind)).at(t.location()))
        link(t.location(),[#name #num])
      }else{r}
    }
    show figure.where(kind:table):f=>{
      let a=f.body.at("children",default:())
      if f.caption!=none and a.len()==2 and a.first().func()==table {
        let n=context f.caption.counter.display(f.caption.numbering)
        let rendered=block(breakable:true,{
          f.caption
          {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align {
            block(sticky:true,above:2pt,text(size:9pt,lang:"en")[Table #n #b.body])
          };a.last()}
          a.first()
          {show block:b=>if b.body.func()==align {b};a.last()}
          context {
            let k=str(counter(figure.where(kind:table)).at(f.location()).first())
            let notes=meta.at("table_notes",default:(:)).at(k,default:())
            if notes.len()>0 {
              set text(size:9pt);set par(first-line-indent:0pt,leading:4pt)
              notes.enumerate().map(((i,note))=>[#super(text(style:"italic",numbering("a",i+1))) #note]).join(h(1em))
            }
          }
        })
        if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,rendered)}else{rendered}
      }else{f}
    }
    if support {
      align(center,block-zero(text(size:16pt,weight:"bold",[Supporting Information])))
      align(center,block-zero([Acta Chimica Sinica / 化学学报]))
      align(center,block-zero(par(justify: false, first-line-indent: 0pt, text(size:14pt,weight:"bold",if got("title_en")=="" {meta.title}else{got("title_en")}))))
      people(en:true,locations:false)
      if got("support_contents")=="yes" {outline(title:[Contents])}
      if "supporting-information" in slots {slots.at("supporting-information")}else{citation-body}
    }else{
      let front=block-zero({
        align(center,block-zero(text(font:zh-sans,size:17pt,weight:"bold",meta.title)))
        people()
        if "abstract" in slots {block-zero([#strong[摘要：]#slots.abstract])}
        if meta.keywords_list.len()>0 {block-zero([#strong[关键词：]#meta.keywords_list.join("；")])}
        {
          set text(font:latin-serif,lang:"en")
          if got("title_en")!="" {align(center,block-zero(par(justify: false, first-line-indent: 0pt, text(size:15pt,weight:"bold",got("title_en")))))}
          people(en:true)
          if "abstract-en" in slots {block-zero([#strong[Abstract: ]#slots.at("abstract-en")])}
          if meta.keywords_en_list.len()>0 {block-zero([#strong[Keywords: ]#meta.keywords_en_list.join("; ")])}
        }
      })
      context {
        if measure(block(width:176mm,front)).height < 410pt {place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))}
        else {page(paper:"a4",margin:(x:17mm,y:26mm),footer:footer,front)}
      }
      citation-body
      if named and "acknowledgements" in slots {low-heading([致谢]);slots.acknowledgements}
      let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
      if "appendix" in slots {render-appendix(slots.appendix, bare:{low-heading([附录])})}
      if slots.at("supporting-information",default:none) not in (none,[],[ ],"") {
        block-zero([支持信息未排入正文稿。请在「导出文件」选择「独立支持信息」，另存为独立文件。])
      }
    }
    if end-ref not in (none,[],[ ]) {
      low-heading(if support {[References]}else{[参考文献]})
      let extras=meta.at("zh_reference_originals",default:(:))
      let bib-entries=slots.at("bib_entries",default:())
      render-bib((slots.at("bib_manual", default: none)),size:9pt,leading:5pt,entry-spacing:5pt)
      if bib-entries.len()>0 {
        let accurate=bib-entries.enumerate().map(((i,e))=>{
          let n=str(i+1)
          let original=extras.at(n,default:"")
          let body=if original=="" {e.body}else{[#e.body#linebreak()（#original）]}
          (..e,label:[\[#n\]],body:body)
        })
        render-bib(oni-bib-default(mode:"hanging",entries:accurate),size:9pt,leading:5pt,entry-spacing:5pt)
      }
    }
    if not support and named and "biography" in slots {low-heading([作者简介]);slots.biography}
    if not support and "graphical-abstract" in slots {
      page(paper:"a4",margin:(x:17mm,y:26mm),{
        set text(font:latin-serif,lang:"en")
        low-heading([Graphical Abstract])
        align(center,block-zero(par(justify: false, first-line-indent: 0pt, text(weight:"bold",got("title_en")))))
        people(en:true,locations:false)
        align(center,context {
          let content=block(width:114mm,slots.at("graphical-abstract"))
          let ht=measure(content).height
          let f=if ht>60mm {60mm/ht}else{1}
          scale(x:f*100%,y:f*100%,reflow:true,content)
        })
        if got("graphical_text")!="" {block-zero(got("graphical_text"))}
      })
    }
  }
}
