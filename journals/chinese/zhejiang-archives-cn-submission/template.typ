#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let get(k)=meta.at(k,default:"")
  let content(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ],())
  let writers=if meta.is_blind{()}else{meta.authors}
  let all=writers.map(a=>a.affiliation_list).flatten()
  let units=all.map(a=>a.name).filter(present).dedup()
  let en-unit(n)=all.find(x=>x.name==n and present(x.at("name_en",default:none)))
  let authors(en:false)=writers.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let u=a.affiliation_list.map(x=>x.name).filter(x=>x in units and (not en or en-unit(x)!=none)).dedup().map(x=>str(units.position(y=>x==y)+1))
    if present(n){[#n#if units.len()>1 and u.len()>0{super(u.join(","))}]}
  }).filter(present).join(if en{", "}else{"　"})
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:writers.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",a:left,sticky:false,space:6pt)=if present(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:.5em,spacing:.5em,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  line(meta.title,font:zh-strong,weight:"bold",size:18pt,a:center,sticky:true,space:9pt)
  line(authors(),a:center,sticky:true)
  if units.len()>0{line(unit-list(),size:10.5pt,a:center,sticky:true)}
  if present(content("abstract")){line([#text(font:zh-strong,weight:"bold")[摘要：]#content("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  line(get("title_en"),font:latin-serif,weight:"bold",size:14pt,a:center,sticky:true,space:9pt)
  line(authors(en:true),font:latin-serif,a:center,sticky:true)
  if units.any(v=>en-unit(v)!=none){line(unit-list(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)}
  if present(content("abstract-en")){line([#strong[Abstract: ]#content("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  content("body")
  if not meta.is_blind and present(content("acknowledgements")){line([#strong[致谢：]#content("acknowledgements")],size:10.5pt)}
  if present(content("appendix")){{
      let ap-content=content("appendix")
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
  if not meta.is_blind and present(get("funding")){line([#strong[基金信息：]#get("funding")],size:10.5pt)}
  if present(content("bibliography")) or present(content("bib_manual")){
    line([参考文献],font:zh-strong,weight:"bold",sticky:true)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      let manual=content("bib_manual")
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5.25pt)
    }
  }
  if not meta.is_blind{
    if present(get("author_contribution")){line([#strong[作者贡献：]#get("author_contribution")],size:10.5pt)}
    if present(get("author_bio")){line([#strong[作者简介：]#get("author_bio")],size:10.5pt)}
    if present(get("author_admin")){line([#strong[投稿行政信息：]#get("author_admin")],size:10.5pt)}
    if present(get("postal_address")){line([#strong[样刊寄送地址：]#get("postal_address")],size:10.5pt)}
  }
}
