#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[(#(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  if cor.len()==0{
    let candidate=people.find(a=>has(a.at("email",default:"")))
    if candidate!=none{cor=(candidate,)}
  }
  let email=cor.map(a=>a.at("email",default:"")).filter(has)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,centered:false,space:5pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:5pt,justify:not centered)
      align(if centered{center}else{left},c)
    })
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:15pt,bold:true,centered:true,sticky:true)
      row(byline(en:true),font:latin-serif,centered:true)
      if people.len()>0{
        let u=people.first().affiliation_list.map(x=>x.at("name_en",default:"")).filter(has)
        if u.len()>0{row(u.join("; "),font:latin-serif,size:11pt,centered:true)}
      }
      if cor.len()>0{
        let firstunits=if people.len()>0{people.first().affiliation_list.map(x=>x.name)}else{()}
        for c in cor{
          let n=c.at("name_en",default:"")
          let u=c.affiliation_list.filter(x=>x.name not in firstunits).map(x=>x.at("name_en",default:"")).filter(has)
          if has(n) or has(c.at("email",default:"")){row([Corresponding author: #n#if u.len()>0{[, #u.join("; ")]}#if has(c.at("email",default:"")){[, Email: #c.email]}],font:latin-serif,size:11pt)}
        }
      }
    }else{
      row(meta.title,font:zh-strong,size:18pt,bold:true,centered:true,sticky:true)
      row(byline(),centered:true)
    }
  }
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#strong(l)#h(.5em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘要：]})#raw],font:if en{latin-serif}else{zh-serif})}
    if parts.len()>0{
      if not has(raw){row([#strong(if en{[Abstract]}else{[摘要]})],font:if en{latin-serif}else{zh-serif},sticky:true)}
      for c in parts{row(c,font:if en{latin-serif}else{zh-serif},space:2pt)}
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif})}
  }
  let line(tag,k)=if has(m(k)){row([#strong(tag)#m(k)])}
  let front-notes()={
    if not meta.is_blind and (has(m("funding")) or units.len()>0 or cor.len()>0){
      footnote(numbering:_=>[],{
        if has(m("funding")){[基金项目：#m("funding")];parbreak()}
        if units.len()>0{[作者单位：#unitline()];parbreak()}
        for c in cor{
          let us=c.affiliation_list.map(x=>x.name).filter(has)
          [通信作者：#c.name#if us.len()>0{[，#us.join("；")]}#if has(c.at("email",default:"")){[，Email：#c.email]}]
          parbreak()
        }
      })
      counter(footnote).update(0)
    }
  }
  let statement(tag,k)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#strong(tag)#v])}
  }
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let collect-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<cjic-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[表],body:t,title:none,note:none,translated:none,footnotes:[]))<cjic-art>])
    content
  }
  show footnote.entry:f=>context {if not query(<cjic-tabnote>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("cjic-tabnote").update(0)
    {
      show footnote:f=>{
        counter("cjic-tabnote").step()
        context {
          let mark=numbering("a",counter("cjic-tabnote").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cjic-tabnote>]
        }
      }
      body
    }
    context {for m in query(selector(<cjic-tabnote>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }}
  }
  let end-art()=context {
    let items=query(<cjic-art>).map(m=>m.value)
    for x in items{
      pagebreak(weak:true)
      let title=if has(x.title){[#x.supplement #if x.n!=none{x.n} #x.title]}
      let en=if has(x.translated){[#if x.kind==table{[Table]}else{[Figure]} #if x.n!=none{x.n} #x.translated]}
      if x.kind==table{
        row(title,bold:true,centered:true,sticky:true)
        row(en,font:latin-serif,bold:true,centered:true,sticky:true)
        table-body(x.body)
      }else{align(center,x.body);row(title,bold:true,centered:true);row(en,font:latin-serif,bold:true,centered:true)}
      if has(x.note){row(x.note,size:10.5pt)}
      x.footnotes
    }
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  let declaration(k,title)={
    row(meta.title,font:zh-strong,size:16pt,bold:true,centered:true)
    row(byline(),centered:true)
    row(title,font:zh-strong,size:14pt,bold:true,centered:true)
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){v}
  }
  let part=m("document_part",d:"main")
  if part=="title-page"{titles();front-notes();titles(en:true)}
  else if part=="contributions"{declaration("author-contributions",[作者贡献声明])}
  else if part=="conflicts"{declaration("competing-interests",[作者利益冲突公开声明])}
  else{
    titles();front-notes();abs()
    titles(en:true);abs(en:true)
    if meta.is_blind{line([基金项目：],"funding_blind")}
    collect-art({
      if has(s("body")){s("body")}
      if has(s("appendix")){appendices(s("appendix"))}
    })
    statement([伦理审批：],"ethics-statement")
    statement([注册信息：],"trial-registration")
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
    if not meta.is_blind{
      line([整理者：],"group_organizer")
      if has(s("collaborator-group")){row([#strong[协作组成员：]#s("collaborator-group")])}
    }
    refs()
    end-art()
    if part=="complete"{
      for (k,t) in (("author-contributions",[作者贡献声明]),("competing-interests",[作者利益冲突公开声明])){
        if has(s(if meta.is_blind{k+"-blind"}else{k})){pagebreak(weak:true);declaration(k,t)}
      }
    }
  }
}
