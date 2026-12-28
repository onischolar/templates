#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  let header=context{
    set text(font:song,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if here().page()==1{
      align(center,[生　态　学　报#linebreak()#text(font:latin-serif)[ACTA ECOLOGICA SINICA]])
    }else{
      grid(columns:(1fr,1fr),align:(left,right),[生　态　学　报],text(font:latin-serif)[Acta Ecologica Sinica])
    }
    line(length:100%,stroke:.45pt)
  }
  set page(paper:"a4",margin:(x:56.7pt,top:72pt,bottom:42.55pt),header:header,header-ascent:7pt,footer-descent:4pt,
    footer:align(center,text(font:latin-serif,size:7.5pt,weight:"bold")[http://www.ecologica.cn]),numbering:none)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:16.5pt,spacing:16.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let kai=zh-kai
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if key=="affiliation"{"name"}else{"name_en"},default:""))
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let centerline(c,font:song,size:10.5pt,leading:3pt,weight:"regular")=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      align(left,text(font:if english{latin-serif}else{kai},size:if english{10.5pt}else{14pt},valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0{super([#nums.join(",")])}]
      }).join(if english{", "}else{"，"})))
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){
          if english{
            let chunks=value.split(regex("(\\d{5,})"))
            let digits=value.matches(regex("\\d{5,}")).map(m=>m.text)
            [#(i+1) #for (j,seg) in chunks.enumerate(){text(font:latin-serif,style:"italic",seg);if j < digits.len(){text(style:"normal",digits.at(j))}}]
          }else{[#(i+1) #value]}
        }
      }).filter(x=>x!=none)
      if rows.len()>0{
        v(3pt)
        block(width:100%,{
          set text(font:if english{latin-serif}else{song},size:9pt,top-edge:9pt,bottom-edge:0pt)
          set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
          rows.join(linebreak())
        })
      }
    }
  }
  let item(lead,c,english:false)=if c!=[]{
    block(width:100%,above:3pt,below:0pt,{
      set text(font:if english{latin-serif}else{song},size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:11.7pt,spacing:11.7pt)
      [#strong(lead)#c]
    })
  }
  let notes=if blind{()}else{
    let direct=s("corresponding-bio")
    let c=if corr==none{(:)}else{corr}
    let mail=c.at("email",default:"")
    (
      if s("funding")!=[]{[基金项目：#s("funding")]},
      if direct!=[]{[通讯作者：#direct]}else if mail!=""{[通讯作者：#(c.name)　E-mail: #link("mailto:"+mail)]},
    ).filter(x=>x!=none)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set text(size:7.5pt,top-edge:7.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      notes.join(parbreak())
    }))
  }
  if not blind and m("manuscript_no")!=""{
    block(above:0pt,below:3pt,{set par(first-line-indent:0pt);text(font:latin-serif,size:9pt)[稿件编号：#m("manuscript_no")]})
  }
  block(width:100%,{
    set par(first-line-indent:0pt,leading:16pt,spacing:16pt,justify:false)
    text(font:hei,size:16pt,top-edge:16pt,meta.title)
  })
  if people.len()>0{v(6pt);block({set par(first-line-indent:0pt,leading:14pt,spacing:14pt);author-lines()})}
  if s("abstract")!=[]{v(7pt);item([摘要：],s("abstract"))}
  if meta.keywords_list.len()>0{item([关键词：],text(meta.keywords_list.join("；")))}
  if m("title_en")!=""{
    v(10pt)
    block(width:100%,{set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false);text(font:latin-serif,size:14pt,top-edge:14pt,m("title_en"))})
  }
  if people.any(a=>a.at("name_en",default:"")!=""){v(6pt);block({set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt);author-lines(english:true)})}
  if s("abstract-en")!=[]{v(6pt);item([Abstract: ],s("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{item([Key Words: ],text(meta.keywords_en_list.join("; ")),english:true)}
  v(9pt)
  let nodes=slots.body.at("children",default:(slots.body,))
  let i=nodes.position(x=>x.func()==heading and x.depth==1)
  let intro=i!=none and repr(nodes.at(i).body).match(regex("引\\s*言|前言|绪论|[Ii]ntroduction"))!=none
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:16.5pt,spacing:16.5pt)
  show heading:set block(sticky:true,above:3pt,below:3pt)
  show heading.where(level:1):set text(font:hei,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:2):set text(font:song,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:song,size:10.5pt,weight:"regular")
  show super:the-cite=>{
    show regex("\\[[0-9,;，；\\-––]+\\]"):marks=>marks.text.replace(regex("[-–]"),"—")
    the-cite
  }
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:hei,size:7.5pt,top-edge:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:7.5pt,weight:"bold")
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Table #f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:7.5pt,weight:"bold")
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  if intro{
    nodes.slice(0,i).join()
    let introductory=nodes.at(i)
    {set heading(numbering:none,outlined:false);show heading:it=>metadata(none);introductory}
    let rest=nodes.slice(i+1)
    let edge=rest.position(x=>x.func()==heading and x.depth==1)
    let split=if edge==none{rest.len()}else{edge}
    for q in rest.slice(0,split){
      if q.func()==heading{
        {set heading(numbering:none);show heading:it=>block(sticky:true,above:3pt,below:3pt,text(it.body,weight:"bold"));q}
      }else{q}
    }
    rest.slice(split).join()
  }else{slots.body}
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
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"))}
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(sticky:true,above:3pt,below:3pt,text(font:hei,weight:"bold",size:10.5pt)[参考文献：])
    {set text(size:7.5pt,top-edge:7.5pt);set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false);slots.at("bib_manual",default:none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:7.5pt,top-edge:7.5pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
}
